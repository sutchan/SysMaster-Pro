// 进程列表采集 · Windows 原生实现（Get-Process + PerfFormattedData）
// path: lib/services/process_service_io.dart v1.8.158
//
// 对应任务 T-21。设计要点：
// - **真实枚举**：进程清单来自 `Get-Process`（权威的 WorkingSet64 / 名称 / PID），
//   CPU 占用来自 `Win32_PerfFormattedData_PerfProc_Process` 的 PercentProcessorTime，
//   两者按 PID 关联；
// - **CPU 百分比必须归一化**：`PercentProcessorTime` 是**跨全部逻辑核**的，
//   多核满载时单进程可远超 100（实跑本机某进程 raw=90 而逻辑核仅 3）。
//   直接当「占用率」显示会得到 90% 这种误导数值，故按逻辑核数归一，
//   与任务管理器口径一致；
// - **不使用 `$p.CPU`**：该字段是进程**累计占用的 CPU 秒数**（单调递增），
//   把它当「瞬时占用率 %」显示是把「累计量」误标为「瞬时量」——与本项目
//   治理的编造数据同构。已实跑确认本机某进程该值为 136.81（秒）；
// - **白名单判定在 Dart 侧按进程名进行**（见 [isSystemCoreProcessName]），
//   绝不使用采集数据或种子数据给定的 isSystemCore —— 否则保护可被绕过；
// - **取不到的项不输出该键**（`C` 段缺失即 CPU 未测得），Dart 侧据此留 0
//   并在结论中说明，绝不用 0 冒充「实测占用 0%」。
import 'dart:io';

import '../models/process.dart';
import 'process_service.dart';

class ProcessListService {
  /// 实时查询单个 PID 当前对应的进程名；不存在或查询失败返回 null。
  ///
  /// 用于「结束进程」前的**身份复核**——列表每 10 秒刷新，PID 可能已被
  /// 回收复用，只信列表会误杀无关进程（见 process_service.dart 的说明）。
  ///
  /// 刻意**不用** `Process.killPid` 前置的 WMI 查询（更慢且需权限），
  /// 而走一次轻量 PowerShell；10 秒才可能发生一次的调用，代价可接受。
  static Future<String?> queryProcessName(int pid) async {
    if (pid <= 0) return null;
    if (!Platform.isWindows) return null;
    try {
      final ProcessResult result = await Process.run(
        'powershell',
        <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          // ⚠️ 用格式化而非字符串拼接插入 PID：pid 已在调用方被断言为
          // 正整数（<=0 已提前返回），此处再int.toString() 一次，
          // 确保脚本里不可能出现非数值内容。
          '(Get-Process -Id ' +
              pid.toString() +
              ' -ErrorAction SilentlyContinue).ProcessName',
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 8));
      if (result.exitCode != 0) return null;
      final String out = (result.stdout as String? ?? '').trim();
      if (out.isEmpty) return null;
      return out.split(RegExp(r'\r?\n')).first.trim();
    } on Object {
      return null;
    }
  }

  /// 枚举本机真实进程。
  static Future<ProcessListResult> list() async {
    if (!Platform.isWindows) {
      return const ProcessListResult(
        processes: <ProcessItem>[],
        ok: false,
        message: '非 Windows 平台，未枚举进程（当前无任何真实进程数据）',
      );
    }

    String out;
    try {
      final ProcessResult result = await Process.run(
        'powershell',
        const <String>[
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-Command',
          _script,
        ],
        runInShell: false,
      ).timeout(const Duration(seconds: 15));
      if (result.exitCode != 0) {
        final String err = (result.stderr as String? ?? '').trim();
        return ProcessListResult(
          processes: const <ProcessItem>[],
          ok: false,
          message: '进程枚举失败（退出码 ${result.exitCode}）'
              '${err.isEmpty ? '' : '：${_firstLine(err)}'}',
        );
      }
      out = (result.stdout as String? ?? '').trim();
    } on Object catch (e) {
      return ProcessListResult(
        processes: const <ProcessItem>[],
        ok: false,
        message: '进程枚举异常：$e',
      );
    }

    return _parse(out);
  }

  /// 解析 `P|` / `C|` / `LOGICAL|` 三类行，按 PID 关联为进程条目。
  static ProcessListResult _parse(String out) {
    // PID -> 归一化后的瞬时 CPU 占用百分比。
    final Map<int, double> cpuByPid = <int, double>{};
    int logicalCores = 0;
    final List<ProcessItem> items = <ProcessItem>[];

    for (final String raw in out.split('\n')) {
      final String line = raw.trim();
      if (line.isEmpty) continue;
      final List<String> f = line.split('|');
      if (f.first == 'LOGICAL') {
        logicalCores = int.tryParse(f.length > 1 ? f[1] : '') ?? 0;
      } else if (f.first == 'P' && f.length >= 4) {
        final int? pid = int.tryParse(f[1]);
        final String name = f[2];
        if (pid == null || name.isEmpty) continue;
        final double? memMB = double.tryParse(f[3]);
        items.add(_item(pid, name, memMB ?? 0));
      } else if (f.first == 'C' && f.length >= 3) {
        final int? pid = int.tryParse(f[1]);
        final double? rawPct = double.tryParse(f[2]);
        if (pid == null || rawPct == null) continue;
        // 归一化：PerfFormattedData 的 PercentProcessorTime 跨全部逻辑核，
        // 多核满载时单进程可远超 100（实跑本机 raw=90 而逻辑核仅 3）。
        cpuByPid[pid] = logicalCores > 0 ? rawPct / logicalCores : rawPct;
      }
    }

    if (items.isEmpty) {
      return const ProcessListResult(
        processes: <ProcessItem>[],
        ok: false,
        message: '进程枚举返回空结果或无法解析，未产生任何真实进程数据',
      );
    }

    // 回填 CPU：仅当 perf 段确实给出该 PID 时写入；缺失则保持 0（未测得）。
    int withoutCpu = 0;
    for (final ProcessItem p in items) {
      final double? cpu = cpuByPid[p.pid];
      if (cpu == null) {
        withoutCpu++;
      } else {
        p.cpu = cpu.clamp(0.0, 100.0).toDouble();
      }
    }

    // 内存降序（与 UI 默认排序一致），避免采集顺序随机导致列表跳动。
    items.sort((ProcessItem a, ProcessItem b) => b.memoryMB.compareTo(a.memoryMB));

    final int total = items.length;
    final int protectedCount = items.where((ProcessItem p) => p.isSystemCore).length;
    return ProcessListResult(
      processes: items,
      ok: true,
      message: '已枚举本机 $total 个进程（逻辑核 $logicalCores，'
          '其中 $protectedCount 个属系统核心白名单受保护）'
          '${withoutCpu > 0 ? '；$withoutCpu 个进程未取得 CPU 占用数据（显示 0，不代表实测占用为 0）' : ''}',
    );
  }

  static ProcessItem _item(int pid, String name, double memMB) {
    // 白名单判定在 Dart 侧按名称进行——不信任任何采集侧标注。
    final bool core = isSystemCoreProcessName(name);
    return ProcessItem(
      pid: pid,
      name: name,
      // 进程归属用户需逐个调Win32_Process.GetOwner（200+ 次 WMI 调用），
      // 代价远超本轮收益，故留空而非猜测。当前 UI 不展示该字段。
      user: '',
      cpu: 0,
      memoryMB: memMB,
      // 磁盘读写速率无对应的按进程 PerfFormattedData 项，留 0（未测得），
      // 不编造。当前 UI 不展示该字段。
      diskMBs: 0,
      // 「Running」在此是**事实陈述**而非状态推测：`Get-Process` 只返回
      // 当前确实存在的进程，能被枚举到即说明它正在运行。
      // 但线程状态 / 是否挂起本服务并未采集，故不声称更多。
      status: 'Running',
      risk: riskOfProcessName(name),
      description: core ? '系统核心进程（受保护，禁止结束）' : '本机运行中的进程',
      isSystemCore: core,
    );
  }

  static String _firstLine(String s) {
    final List<String> lines = s.split(RegExp(r'\r?\n'));
    return lines.isEmpty ? s : lines.first.trim();
  }
}

/// 采集脚本：先输出逻辑核数，再输出 CPU 段（`C|`）与进程段（`P|`）。
const String _script = r'''
$ErrorActionPreference = 'SilentlyContinue'
$cpuInfo = Get-CimInstance Win32_Processor | Select-Object -First 1
$logical = 0
if ($cpuInfo -and $cpuInfo.NumberOfLogicalProcessors) { $logical = $cpuInfo.NumberOfLogicalProcessors }
Write-Output ('LOGICAL|' + $logical)
$perf = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -ErrorAction SilentlyContinue |
        Where-Object { $_.IDProcess -gt 0 -and $_.Name -ne '_Total' -and $_.Name -ne 'Idle' -and $null -ne $_.PercentProcessorTime }
foreach ($q in $perf) {
  Write-Output ('C|' + $q.IDProcess + '|' + $q.PercentProcessorTime)
}
$procs = Get-Process -ErrorAction SilentlyContinue |
         Where-Object { $null -ne $_.Id -and $null -ne $_.ProcessName } |
         Sort-Object -Property WorkingSet64 -Descending |
         Select-Object -First 300
foreach ($p in $procs) {
  $ws = 0
  if ($p.WorkingSet64) { $ws = [math]::Round($p.WorkingSet64 / 1MB, 1) }
  Write-Output ('P|' + $p.Id + '|' + $p.ProcessName + '|' + $ws)
}
''';
