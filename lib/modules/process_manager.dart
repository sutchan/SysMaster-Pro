import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' if (dart.library.html) 'dart:html' as io;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import 'package:process_run/process_run.dart' as pr;
import './log_manager.dart';

/// 进程优先级枚举
enum ProcessPriority {
  idle,
  belowNormal,
  normal,
  aboveNormal,
  high,
  realtime,
}

/// 进程节点类，用于构建进程树结构
class ProcessNode {
  final ProcessInfo process;
  final List<ProcessNode> children;

  ProcessNode({
    required this.process,
    required this.children,
  });

  /// 获取所有子进程节点
  List<ProcessNode> getAllChildren() {
    final allChildren = <ProcessNode>[];
    for (final child in children) {
      allChildren.add(child);
      allChildren.addAll(child.getAllChildren());
    }
    return allChildren;
  }

  /// 获取节点总数（包含当前节点和所有子节点）
  int getTotalNodeCount() {
    int count = 1; // 当前节点
    for (final child in children) {
      count += child.getTotalNodeCount();
    }
    return count;
  }

  /// 获取总内存使用量（包含当前进程和所有子进程）
  int getTotalMemoryUsage() {
    int totalMemory = process.memoryUsageMB;
    for (final child in children) {
      totalMemory += child.getTotalMemoryUsage();
    }
    return totalMemory;
  }

  @override
  String toString() {
    return 'ProcessNode{process: ${process.processName} (${process.processId}), '
        'children: ${children.length}}';
  }
}

/// 进程信息类
class ProcessInfo {
  final int processId;
  final String processName;
  final String executablePath;
  final int memoryUsageMB;
  final double cpuUsagePercent;
  final String userName;
  final DateTime startTime;
  final String description;
  final int parentProcessId;
  final String processState; // 'running' 或 'notResponding'

  ProcessInfo({
    required this.processId,
    required this.processName,
    required this.executablePath,
    required this.memoryUsageMB,
    required this.cpuUsagePercent,
    required this.userName,
    required this.startTime,
    required this.description,
    this.parentProcessId = 0,
    this.processState = 'running',
  });

  @override
  String toString() {
    return '''
进程ID: $processId
进程名称: $processName
可执行路径: $executablePath
内存使用: ${memoryUsageMB}MB
CPU使用率: ${cpuUsagePercent.toStringAsFixed(1)}%
用户名: $userName
启动时间: $startTime
描述: $description
父进程ID: $parentProcessId
进程状态: $processState
''';
  }
}

/// 鏉╂稓鈻肩粻锛勬倞閸ｃ劎琚?class ProcessState {
  static const String running = 'running';
  static const String notResponding = 'notResponding';
}

class ProcessManager {
  /// 閺嬪嫰鈧姴鍤遍弫?  ProcessManager() {
    LogManager.logInfo('鏉╂稓鈻肩粻锛勬倞閸ｃ劌鍨垫慨瀣', 'ProcessManager');
  }

  /// 閼惧嘲褰囨潻鎰攽娑擃厾娈戞潻娑氣柤閸掓銆?  Future<List<ProcessInfo>> getRunningProcesses() async {
    LogManager.logInfo('閼惧嘲褰囨潻鎰攽娑擃厾娈戞潻娑氣柤閸掓銆?, 'ProcessManager');
    final processes = <ProcessInfo>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 閸︹晸indows娑撳﹨骞忛崣鏍箻缁嬪淇婇幁?        processes.addAll(await _getWindowsProcesses());
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // 閸︹啓inux/Mac娑撳﹨骞忛崣鏍箻缁嬪淇婇幁?        processes.addAll(await _getUnixProcesses());
      }

      // 濡偓濞村绻樼粙瀣惙鎼存梻濮搁幀?      await _updateProcessStates(processes);

      LogManager.logInfo('成功閼惧嘲褰囬崚?${processes.length} 娑擃亣绻樼粙瀣╀繆閹?, 'ProcessManager');
    } catch (e) {
      LogManager.logError('閼惧嘲褰囨潻娑氣柤閸掓銆冮敊璇? $e', 'ProcessManager');
    }

    return processes;
  }

  /// 閺囧瓨鏌婃潻娑氣柤閸濆秴绨查悩鑸碘偓?  Future<void> _updateProcessStates(List<ProcessInfo> processes) async {
    LogManager.logInfo('閺囧瓨鏌婃潻娑氣柤閸濆秴绨查悩鑸碘偓?, 'ProcessManager');
    
    // 使用楠炶泛褰傞弬鐟扮础濡偓濞村顦挎稉顏囩箻缁嬪娈戦崫宥呯安閻樿埖鈧緤绱濋幓鎰扮彯閺佸牏宸?    final futures = <Future<void>>[];
    
    for (final process in processes) {
      futures.add(Future(() async {
        try {
          final isNotResponding = await isProcessNotResponding(process.processId);
          if (isNotResponding == true) {
            // 閸掓稑缂撻弬鎵畱ProcessInfo鐎圭偘绶ユ禒銉︽纯閺傛壆濮搁幀?            final index = processes.indexOf(process);
            if (index != -1) {
              processes[index] = ProcessInfo(
                processId: process.processId,
                processName: process.processName,
                executablePath: process.executablePath,
                memoryUsageMB: process.memoryUsageMB,
                cpuUsagePercent: process.cpuUsagePercent,
                userName: process.userName,
                startTime: process.startTime,
                description: process.description,
                parentProcessId: process.parentProcessId,
                processState: ProcessState.notResponding,
              );
            }
          }
        } catch (e) {
          LogManager.logDebug('鏇存柊杩涚▼ $process.processId 鐘舵€佸け璐? $e', 'ProcessManager');
        }
      }));
    }
    
    // 缁涘绶熼幍鈧張澶屽Ц閹焦顥呭ù瀣暚閹?    await Future.wait(futures);
  }

  /// 閼惧嘲褰囨潻鎰攽娑擃厾娈戞潻娑氣柤閺佷即鍣?  /// 娑撹桨绨￠弫鍫㈠芳閿涘矁绻栨稉顏呮煙濞夋洜娲块幒銉ㄧ殶閻⑩暎etRunningProcesses楠炴儼绻戦崶鐐电波閺嬫粎娈戦梹鍨
  Future<int> getRunningProcessesCount() async {
    LogManager.logInfo('閼惧嘲褰囨潻鎰攽娑擃厾娈戞潻娑氣柤閺佷即鍣?, 'ProcessManager');
    try {
      final processes = await getRunningProcesses();
      return processes.length;
    } catch (e) {
      LogManager.logError('閼惧嘲褰囨潻娑氣柤閺佷即鍣洪敊璇? $e', 'ProcessManager');
      return 0; // 閸戞椽鏁婇弮鎯扮箲閸?
    }
  }

  /// 閼惧嘲褰嘩indows缁崵绮烘潻娑氣柤娣団剝浼?  Future<List<ProcessInfo>> _getWindowsProcesses() async {
    final processes = <ProcessInfo>[];

    try {
      // 使用PowerShell閼惧嘲褰囬弴鏉戝弿闂堛垻娈戞潻娑氣柤娣団剝浼呴敍灞藉櫤鐏忔垵顦垮▎陇鐨熼悽銊ヮ樆闁劌鎳℃禒銈忕礉楠炶泛瀵橀崥顐ゅ煑鏉╂稓鈻糏D
      final result = await pr.runExecutableArguments('powershell', [
        '-Command',
        "Get-Process | Select-Object Id, Name, Path, WorkingSet, CPU, StartTime, Description, @{Name='ParentId'; Expression={\$_.Parent.Id}} | ConvertTo-Json -Depth 2"
      ]);

      // 鐟欙絾鐎絁SON缂佹挻鐏?      try {
        final jsonData = result.stdout.toString().trim();
        if (jsonData.isNotEmpty && jsonData != 'null') {
          final dynamic processesJson = jsonDecode(jsonData);
          if (processesJson is List) {
            for (final processJson in processesJson) {
              if (processJson is Map<String, dynamic>) {
                try {
                  final processId = processJson['Id'] as int;
                  final processName = processJson['Name'] as String;
                  final executablePath = processJson['Path'] as String? ?? '';
                  final workingSet = processJson['WorkingSet'] as int? ?? 0;
                  final cpu = processJson['CPU'] as num? ?? 0;
                  final startTimeStr = processJson['StartTime'] as String?;
                  final description =
                      processJson['Description'] as String? ?? '';
                  final parentProcessId = processJson['ParentId'] as int? ?? 0;

                  // 璁＄畻鍐呭瓨使用閲?杞崲涓篗B)
                  final memoryUsageMB = (workingSet / (1024 * 1024)).round();

                  // 纭繚CPU使用鐜囦笉涓鸿礋
                  final cpuUsagePercent = (cpu < 0 ? 0 : cpu).toDouble();

                  // 澶勭悊鍚姩鏃堕棿
                  DateTime startTime;
                  if (startTimeStr != null && startTimeStr.isNotEmpty) {
                    try {
                      startTime = DateTime.parse(startTimeStr);
                    } catch (e) {
                      // 婵″倹鐏夌憴锝嗙€介敊璇敍灞煎▏閻劌缍嬮崜宥嗘闂傜繝缍旀稉娲帛鐠併倕鈧?                      startTime = DateTime.now();
                    }
                  } else {
                    startTime = DateTime.now();
                  }

                  // 濞ｈ濮炴潻娑氣柤娣団剝浼呴崚鏉垮灙鐞?                  processes.add(ProcessInfo(
                    processId: processId,
                    processName: processName,
                    executablePath: executablePath,
                    memoryUsageMB: memoryUsageMB,
                    cpuUsagePercent: cpuUsagePercent,
                    userName: '閺堫亞鐓￠悽銊﹀煕', // 閸︹晸indows娑撳﹨骞忛崣鏍暏閹村嘲鎮曢棁鈧憰渚€顤傛径鏍畱閸涙垝鎶?                    startTime: startTime,
                    description: description,
                    parentProcessId: parentProcessId,
                  ));
                } catch (e) {
                  LogManager.logDebug(
                      '鐟欙絾鐎芥潻娑氣柤JSON閿欒: $processJson, 闁挎瑨顕? $e', 'ProcessManager');
                }
              }
            }
          }
        }
      } catch (e) {
        LogManager.logError('鐟欙絾鐎芥潻娑氣柤JSON数据閿欒: $e', 'ProcessManager');
      }

      // 閼惧嘲褰囨潻娑氣柤閻劍鍩涢崥宥忕礄闂団偓鐟曚線顤傛径鏍畱PowerShell閸涙垝鎶ら敍?      try {
        // 使用閺囨潙鐣ㄩ崗銊ф畱閺傜懓绱￠弸鍕紦PowerShell閸涙垝鎶ら敍宀勪缉閸忓秴鐡х粭锔胯鏉烆兛绠熼梻顕€顣?        final script = '''
        Get-Process | 
        ForEach-Object {
          \$processId = \$_.Id
          \$ownerInfo = Get-WmiObject -Class Win32_Process -Filter "ProcessId=\$processId" | 
                      Select-Object -ExpandProperty GetOwner
          \$_.UserName = if (\$ownerInfo) { \$ownerInfo.User } else { '閺堫亞鐓￠悽銊﹀煕' }
          \$_ | Select-Object Id, UserName
        } | ConvertTo-Json -Depth 2
        ''';

        final usernameResult =
            await pr.runExecutableArguments('powershell', ['-Command', script]);

        final usernameJsonData = usernameResult.stdout.toString().trim();
        if (usernameJsonData.isNotEmpty && usernameJsonData != 'null') {
          final dynamic usernameJson = jsonDecode(usernameJsonData);
          if (usernameJson is List) {
            final Map<int, String> pidToUsername = {};

            for (final item in usernameJson) {
              if (item is Map<String, dynamic>) {
                try {
                  final pid = item['Id'] as int;
                  final username = item['UserName'] as String? ?? '閺堫亞鐓￠悽銊﹀煕';
                  pidToUsername[pid] = username;
                } catch (e) {
                  LogManager.logDebug(
                      '鐟欙絾鐎介悽銊﹀煕閸氬布SON閿欒: $item, 闁挎瑨顕? $e', 'ProcessManager');
                }
              }
            }

            // 閺囧瓨鏌婃潻娑氣柤閻ㄥ嫮鏁ら幋宄版倳
            for (var process in processes) {
              if (pidToUsername.containsKey(process.processId)) {
                // 閸掓稑缂撻弬鎵畱ProcessInfo鐎圭偘绶ユ禒銉︽纯閺傛壆鏁ら幋宄版倳
                final index = processes.indexOf(process);
                processes[index] = ProcessInfo(
                  processId: process.processId,
                  processName: process.processName,
                  executablePath: process.executablePath,
                  memoryUsageMB: process.memoryUsageMB,
                  cpuUsagePercent: process.cpuUsagePercent,
                  userName: pidToUsername[process.processId]!,
                  startTime: process.startTime,
                  description: process.description,
                );
              }
            }
          }
        }
      } catch (e) {
        LogManager.logError('閼惧嘲褰囨潻娑氣柤閻劍鍩涢崥宥呫亼鐠? $e', 'ProcessManager');
      }
    } catch (e) {
      LogManager.logError('閼惧嘲褰嘩indows鏉╂稓鈻兼穱鈩冧紖閿欒: $e', 'ProcessManager');
    }

    return processes;
  }

  /// 閼惧嘲褰嘦nix/Linux/Mac缁崵绮烘潻娑氣柤娣団剝浼?  Future<List<ProcessInfo>> _getUnixProcesses() async {
    final processes = <ProcessInfo>[];

    try {
      // 閸︹晳nix缁崵绮烘稉濠忕礉使用ps閸涙垝鎶ら懢宄板絿鏉╂稓鈻兼穱鈩冧紖
      final result = await pr.runExecutableArguments('ps', [
        'aux',
      ]);

      // 閼惧嘲褰囬悥鎯扮箻缁嬪┉D娣団剝浼?      final ppidResult = await pr.runExecutableArguments('ps', ['-eo', 'pid,ppid,comm']);
      final Map<int, int> processParentMap = {};
      
      if (ppidResult.exitCode == 0) {
        final ppidLines = ppidResult.stdout.toString().split('\n');
        for (final line in ppidLines) {
          if (line.trim().isEmpty) continue;
          final parts = line.trim().split(RegExp(r'\s+'));
          if (parts.length >= 2) {
            final pid = int.tryParse(parts[0]);
            final ppid = int.tryParse(parts[1]);
            if (pid != null && ppid != null) {
              processParentMap[pid] = ppid;
            }
          }
        }
      }

      final lines = result.stdout.toString().split('\n');
      for (var i = 1; i < lines.length; i++) {
        // 鐠哄疇绻冮弽鍥暯鐞?        final line = lines[i].trim();
        if (line.isNotEmpty) {
          try {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 11) {
              final userName = parts[0];
              final pid = int.parse(parts[1]);
              final cpuUsage = double.parse(parts[2]);
              final memoryUsageStr = parts[5];
              
              // 鐟欙絾鐎介崘鍛摠使用闁?- 濞夈劍鍓伴敍姘躬ps aux娑擃叏绱漅SS闁艾鐖舵禒顧態娑撳搫宕熸担?              int memoryUsageMB = 0;
              if (memoryUsageStr.endsWith('M')) {
                memoryUsageMB = int.parse(
                    memoryUsageStr.substring(0, memoryUsageStr.length - 1));
              } else if (memoryUsageStr.endsWith('G')) {
                memoryUsageMB = (double.parse(memoryUsageStr.substring(
                            0, memoryUsageStr.length - 1)) *
                        1024)
                    .round();
              } else {
                try {
                  // 闁艾鐖秔s aux閻ㄥ嚧SS閸掓ぞ浜扠B娑撳搫宕熸担?                  final memoryUsageKB = int.parse(memoryUsageStr);
                  memoryUsageMB = (memoryUsageKB / 1024).round();
                } catch (e) {
                  memoryUsageMB = 0;
                }
              }

              // 閼惧嘲褰囨潻娑氣柤閸氬秶袨
              String processName = parts[10];
              
              // 鐎甸€涚艾鐎瑰本鏆ｉ崨鎴掓姢鐞涘矉绱濋棁鈧憰浣哥殺閸氬海鐢婚柈銊ュ瀻閸氬牆鑻?              String fullCommand = '';
              if (parts.length > 10) {
                fullCommand = parts.sublist(10).join(' ');
                // 閹绘劕褰囨潻娑氣柤閸氬秶袨閿涘牆鎳℃禒銈囶儑娑撯偓娑擃亪鍎撮崚鍡礆
                if (fullCommand.contains('/')) {
                  final pathParts = fullCommand.split('/');
                  processName = pathParts.last;
                } else if (fullCommand.contains(' ')) {
                  processName = fullCommand.split(' ')[0];
                }
              }
              
              final parentProcessId = processParentMap[pid] ?? 0;
              
              // 鐏忔繆鐦懢宄板絿鏉╂稓鈻奸惃鍕讲閹笛嗩攽文件鐠侯垰绶為崪灞芥儙閸斻劍妞傞梻?              String executablePath = '';
              DateTime startTime = DateTime.now();
              String description = '';
              
              try {
                // 閼惧嘲褰囨潻娑氣柤閻ㄥ嫬褰查幍褑顢戞枃浠剁捄顖氱窞 - MacOS使用ps -o comm=
                if (io.Platform.isMacOS) {
                  final pathResult = await pr.runExecutableArguments('ps', [
                    '-o', 'comm=',
                    '-p', pid.toString()
                  ]);
                  executablePath = pathResult.stdout.toString().trim();
                  
                  // 婵″倹鐏塩omm=娑撳秴瀵橀崥顐㈢暚閺佺鐭惧鍕剁礉鐏忔繆鐦娇鐢╨sof閼惧嘲褰?                  if (!executablePath.contains('/')) {
                    final lsofResult = await pr.runExecutableArguments('lsof', [
                      '-p', pid.toString(),
                      '-Fn'
                    ]);
                    final lsofOutput = lsofResult.stdout.toString();
                    // 閺屻儲澹榥瀵偓婢跺娈戠悰宀嬬礉閸欘垵鍏橀崠鍛儓鐠侯垰绶炴穱鈩冧紖
                    final lines = lsofOutput.split('\n');
                    for (final lsofLine in lines) {
                      if (lsofLine.startsWith('n')) {
                        final path = lsofLine.substring(1);
                        if (path.endsWith(processName)) {
                          executablePath = path;
                          break;
                        }
                      }
                    }
                  }
                }
                
                // 閼惧嘲褰囨潻娑氣柤閸氼垰濮╅弮鍫曟？ - 使用ps -o lstart
                final startResult = await pr.runExecutableArguments('ps', [
                  '-o', 'lstart=',
                  '-p', pid.toString()
                ]);
                final startStr = startResult.stdout.toString().trim();
                if (startStr.isNotEmpty) {
                  // 鐟欙絾鐎絧s鏉堟挸鍤惃鍕儙閸斻劍妞傞梻鏉戠摟缁楋缚瑕?                  // 閺嶇厧绱￠柅姘埗娑? "Wed May 17 10:30:00 2023"
                  try {
                    final dateParts = startStr.split(' ');
                    if (dateParts.length >= 5) {
                      final month = _getMonthNumber(dateParts[1]);
                      final day = int.parse(dateParts[2]);
                      final timeParts = dateParts[3].split(':');
                      final year = int.parse(dateParts[4]);
                      
                      if (month != null && timeParts.length >= 2) {
                        startTime = DateTime(
                          year,
                          month,
                          day,
                          int.parse(timeParts[0]),
                          int.parse(timeParts[1]),
                          timeParts.length > 2 ? int.parse(timeParts[2]) : 0
                        );
                      }
                    }
                  } catch (e) {
                    LogManager.logDebug('瑙ｆ瀽杩涚▼鍚姩鏃堕棿閿欒: $e', 'ProcessManager');
                  }
                }
                
                // 鐏忔繆鐦懢宄板絿鏉╂稓鈻奸幓蹇氬牚閿涘牆婀狹acOS娑撳﹤褰叉禒銉ょ矤閸欘垱澧界悰灞炬瀮娴犳儼鐭惧鍕腹鐎电》绱?                if (executablePath.isNotEmpty) {
                  description = executablePath;
                  // 閸︹垥acOS娑撳绱濈亸婵婄槸閼惧嘲褰囨惔鏃傛暏缁嬪绨穱鈩冧紖
                  if (io.Platform.isMacOS && executablePath.contains('.app/')) {
                    try {
                      final appPath = executablePath.split('.app/')[0] + '.app';
                      final mdlsResult = await pr.runExecutableArguments('mdls', [
                        '-name', 'kMDItemDisplayName',
                        '-raw', appPath
                      ]);
                      final displayName = mdlsResult.stdout.toString().trim();
                      if (displayName.isNotEmpty) {
                        description = displayName;
                      }
                    } catch (e) {
                      // 婵″倹鐏夐懢宄板絿閿欒閿涘奔绻氶幐浣峰▏閻劏鐭惧鍕稊娑撶儤寮挎潻?                    }
                  }
                }
              } catch (e) {
                LogManager.logDebug('鑾峰彇杩涚▼璇︾粏淇℃伅閿欒: $e', 'ProcessManager');
              }

              processes.add(ProcessInfo(
                processId: pid,
                processName: processName,
                executablePath: executablePath,
                memoryUsageMB: memoryUsageMB,
                cpuUsagePercent: cpuUsage,
                userName: userName,
                startTime: startTime,
                description: description,
                parentProcessId: parentProcessId,
              ));
            }
          } catch (e) {
            LogManager.logDebug(
                '瑙ｆ瀽Unix杩涚▼淇℃伅错误: $line, 閿欒: $e', 'ProcessManager');
          }
        }
      }
    } catch (e) {
      LogManager.logError('鑾峰彇Unix杩涚▼淇℃伅错误: $e', 'ProcessManager');
    }

    return processes;
  }
  
  /// 鐏忓棙婀€娴犺棄鎮曠粔鎷屾祮閹诡澀璐熼弫鏉跨摟
  int? _getMonthNumber(String monthName) {
    final monthMap = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    return monthMap[monthName];
  }

  /// 缂佸牊顒涙潻娑氣柤
  Future<bool> terminateProcess(int processId, {bool force = false}) async {
    LogManager.logInfo('缂佸牊顒涙潻娑氣柤ID: $processId, 瀵搫鍩? $force', 'ProcessManager');

    try {
      // 妫€娴嬨儴绻樼粙瀣Ц閸氾箑鐡ㄩ崷?      if (!await isProcessRunning(processId)) {
        LogManager.logWarning('鏉╂稓鈻糏D: $processId 娑撳秴鐡ㄩ崷銊﹀灗瀹歌尙绮撳?, 'ProcessManager');
        return false;
      }

      // 妫€娴嬨儲妲搁崥锔胯礋缁崵绮洪崗鎶芥暛鏉╂稓鈻?      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('鐏忔繆鐦紒鍫燁剾缁崵绮洪崗鎶芥暛鏉╂稓鈻? $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 閸︹晸indows娑撳﹦绮撳銏ｇ箻缁?        return await _terminateWindowsProcess(processId, force);
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // 閸︹晳nix缁崵绮烘稉濠勭矒濮濄垼绻樼粙?        return await _terminateUnixProcess(processId, force);
      }
    } catch (e) {
      LogManager.logError('缂佸牊顒涙潻娑氣柤閿欒: $e', 'ProcessManager');
    }

    return false;
  }

  /// 瀵搫鍩楃紒鎾存将閺冪姴鎼锋惔鏃囩箻缁?  Future<bool> forceTerminateUnresponsiveProcess(int processId) async {
    LogManager.logInfo('瀵搫鍩楃紒鎾存将閺冪姴鎼锋惔鏃囩箻缁嬪┉D: $processId', 'ProcessManager');

    try {
      // 妫€娴嬨儴绻樼粙瀣Ц閸氾缚璐熺化鑽ょ埠閸忔娊鏁潻娑氣柤
      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('鐏忔繆鐦鍝勫煑缂佸牊顒涚化鑽ょ埠閸忔娊鏁潻娑氣柤: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 閸︹晸indows娑撳﹣濞囬悽鈺癮skkill閸涙垝鎶ゅ鍝勫煑缂佹挻娼弮鐘叉惙鎼存棁绻樼粙?        await pr.runExecutableArguments('taskkill', [
          '/PID',
          processId.toString(),
          '/F',
          '/T'
        ]);
        LogManager.logInfo('Windows娑撳﹤宸遍崚鍓佺波閺夌喐妫ら崫宥呯安鏉╂稓鈻兼垚鍔?, 'ProcessManager');
      } else if (!kIsWeb && io.Platform.isLinux) {
        // 閸︹啓inux娑撳﹣濞囬悽鈺ll -9瀵搫鍩楃紒鍫燁剾鏉╂稓鈻?        io.Process.killPid(processId, io.ProcessSignal.sigkill);
        // 缁涘绶熸潻娑氣柤缂佸牊顒?        await Future.delayed(const Duration(milliseconds: 500));
        LogManager.logInfo('Linux娑撳﹤宸遍崚鍓佺波閺夌喐妫ら崫宥呯安鏉╂稓鈻兼垚鍔?, 'ProcessManager');
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // 閸︹暕acOS娑撳﹣濞囬悽鈺ll -9瀵搫鍩楃紒鍫燁剾鏉╂稓鈻?        io.Process.killPid(processId, io.ProcessSignal.sigkill);
        LogManager.logInfo('macOS娑撳﹤宸遍崚鍓佺波閺夌喐妫ら崫宥呯安鏉╂稓鈻兼垚鍔?, 'ProcessManager');
      }

      return true;
    } catch (e) {
      LogManager.logError('瀵搫鍩楃紒鎾存将閺冪姴鎼锋惔鏃囩箻缁嬪銇戠拹? $e', 'ProcessManager');
      return false;
    }
  }

  /// 濡偓濞村妫ら崫宥呯安鏉╂稓鈻?  Future<List<ProcessInfo>> detectUnresponsiveProcesses() async {
    LogManager.logInfo('濡偓濞村妫ら崫宥呯安鏉╂稓鈻?, 'ProcessManager');
    final unresponsiveProcesses = <ProcessInfo>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // 閸︹晸indows娑撳﹣濞囬悽鈮抩werShell濡偓濞村妫ら崫宥呯安鏉╂稓鈻?        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          "Get-Process | Where-Object { !\$_.Responding } | Select-Object Id, ProcessName, Path, CPU, WorkingSet, StartTime, UserName | ConvertTo-Json"
        ]);

        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          final processesJson = json.decode(output);
          if (processesJson is List) {
            for (var process in processesJson) {
              // 鐏忓捈SON数据鏉烆剚宕叉稉绡渞ocessInfo鐎电钖?              final processId = process['Id'] ?? 0;
              
              // 閼惧嘲褰囩€瑰本鏆ｆ潻娑氣柤娣団剝浼?              final fullProcessInfo = await getProcessById(processId);
              if (fullProcessInfo != null) {
                unresponsiveProcesses.add(fullProcessInfo);
              }
            }
          }
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux娑撳﹦娈戠粻鈧崡鏇燁梾濞村鈧槒绶?        // 鏉╂瑩鍣蜂娇鐢ㄩ崺鐑樻拱閺傝纭堕敍灞界杽闂勫懎鐤勯悳鏉垮讲閼充粙娓剁憰浣规纯婢跺秵娼呴惃鍕梾濞村婧€閸?        final processes = await getRunningProcesses();
        // 缁犫偓閸栨牜銇氭笟瀣剁窗妫€娴嬵檳PU使用閻滃洤绱撶敮鎼佺彯閻ㄥ嫯绻樼粙?        for (var process in processes) {
          if (process.cpuUsagePercent > 90 && process.memoryUsageMB > 500) {
            unresponsiveProcesses.add(process);
          }
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // macOS娑撳﹣濞囬悽鈺瑂閸涙垝鎶ら懢宄板絿鏉╂稓鈻奸悩鑸碘偓?          final result = await pr.runExecutableArguments('ps', [
          '-eo',
          'pid,command,%cpu,rss,start,user,state'
        ]);

        final lines = result.stdout.toString().trim().split('\n');
        // 鐠哄疇绻冮弽鍥暯鐞?        for (var i = 1; i < lines.length; i++) {
          final parts = lines[i].split(RegExp(r'\s+'));
          if (parts.length >= 7) {
            final processId = int.tryParse(parts[0]) ?? 0;
            final state = parts[6];
            
            // 妫€娴嬨儴绻樼粙瀣Ц閹焦妲搁崥锕€褰查懗鍊熴€冪粈鐑樻￥閸濆秴绨?            if (state.contains('T') || state.contains('Z')) {
              final fullProcessInfo = await getProcessById(processId);
              if (fullProcessInfo != null) {
                unresponsiveProcesses.add(fullProcessInfo);
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('濡偓濞村妫ら崫宥呯安鏉╂稓鈻奸敊璇? $e', 'ProcessManager');
    }

    LogManager.logInfo('閸欐垹骞?${unresponsiveProcesses.length} 娑擃亝妫ら崫宥呯安鏉╂稓鈻?, 'ProcessManager');
    return unresponsiveProcesses;
  }

  /// 閸︹晸indows娑撳﹦绮撳銏ｇ箻缁?  Future<bool> _terminateWindowsProcess(int processId, bool force) async {
    try {
      await pr.runExecutableArguments('powershell', [
        '-Command',
        force
            ? "Stop-Process -Id $processId -Force"
            : "Stop-Process -Id $processId"
      ]);

      // 妫€娴嬨儴绻樼粙瀣Ц閸氾箒绻曢崷銊ㄧ箥鐞?      return !await isProcessRunning(processId);
    } catch (e) {
      LogManager.logError('Windows缂佸牊顒涙潻娑氣柤閿欒: $e', 'ProcessManager');
      return false;
    }
  }

  /// 閸︹晳nix缁崵绮烘稉濠勭矒濮濄垼绻樼粙?  Future<bool> _terminateUnixProcess(int processId, bool force) async {
    try {
      final signal = force ? 'KILL' : 'TERM';
      await pr.runExecutableArguments('kill', [
        '-$signal',
        processId.toString(),
      ]);

      // 妫€娴嬨儴绻樼粙瀣Ц閸氾箒绻曢崷銊ㄧ箥鐞?      return !await isProcessRunning(processId);
    } catch (e) {
      LogManager.logError('Unix缂佸牊顒涙潻娑氣柤閿欒: $e', 'ProcessManager');
      return false;
    }
  }

  /// 妫€娴嬨儴绻樼粙瀣Ц閸氾附妫ら崫宥呯安
  Future<bool> isProcessNotResponding(int processId) async {
    LogManager.logInfo('妫€娴嬨儴绻樼粙濠璂: $processId 是否閺冪姴鎼锋惔?, 'ProcessManager');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // Windows平台使用PowerShell妫€娴嬨儴绻樼粙瀣惙鎼存梻濮搁幀?        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          "\$process = Get-Process -Id $processId -ErrorAction SilentlyContinue; if (\$process) { \$process.Responding -eq \$false } else { \$false }"
        ]);
        
        final output = result.stdout.toString().trim().toLowerCase();
        return output == 'true';
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // MacOS平台使用AppleScript妫€娴嬨儱绨查悽銊р柤鎼村繐鎼锋惔鏃傚Ц閹?        // 濞夈劍鍓伴敍姘崇箹閸欘亪鈧倻鏁ゆ禍搴㈡箒GUI閻ㄥ嫬绨查悽銊р柤鎼?        try {
          // 閸忓牊顥呴弻銉ㄧ箻缁嬪妲搁崥锕€鐡ㄩ崷?          if (!await isProcessRunning(processId)) {
            return false;
          }
          
          // 閼惧嘲褰囨潻娑氣柤閸氬秶袨
          final nameResult = await pr.runExecutableArguments('ps', [
            '-o', 'comm=',
            '-p', processId.toString()
          ]);
          final processName = nameResult.stdout.toString().trim();
          
          // 使用AppleScript妫€娴嬨儱绨查悽銊︽Ц閸氾附婀丟UI楠炴湹绗栭弮鐘叉惙鎼?          // 鏉╂瑧顫掗弬瑙勭《鐎靛綊娼狦UI鏉╂稓鈻兼导姘崇箲閸ョ偤鏁婄拠顖ょ礉閹碘偓娴犮儵娓剁憰浣稿礋閻欘剙顦╅悶?          final appleScript = '''
            tell application "System Events"
              set appList to name of every application process whose background only is false
              if "$processName" is in appList then
                set notRespondingApps to name of every application process whose background only is false and not responding is true
                return "$processName" is in notRespondingApps
              else
                return false
              end if
            end tell
          ''';
          
          final scriptResult = await pr.runExecutableArguments('osascript', [
            '-e', appleScript
          ]);
          
          return scriptResult.stdout.toString().trim().toLowerCase() == 'true';
        } catch (e) {
          // 婵″倹鐏堿ppleScript閺傝纭堕敊璇敍灞绢梾閺屻儴绻樼粙瀣Ц閹?          final stateResult = await pr.runExecutableArguments('ps', [
            '-o', 'state=',
            '-p', processId.toString()
          ]);
          
          final state = stateResult.stdout.toString().trim();
          // 妫€娴嬨儴绻樼粙瀣Ц閹焦妲搁崥锕併€冪粈鍝勫讲閼宠姤妫ら崫宥呯安 (T=stopped, Z=zombie)
          return state.contains('T') || state.contains('Z');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // Linux平台閻ㄥ嫮鐣濋崠鏍梾濞?        // 鐎甸€涚艾GUI鎼存梻鏁ら敍灞藉讲娴犮儲顥呴弻銉х崶閸欙絿顓搁悶鍡楁珤閻樿埖鈧緤绱濇担鍡氱箹闂団偓鐟曚線顤傛径鏍畱鎼存挻鏁幐?        // 鏉╂瑩鍣蜂娇鐢ㄩ崺鐑樻拱閻ㄥ埦s閻樿埖鈧焦顥呴弻?        final stateResult = await pr.runExecutableArguments('ps', [
          '-o', 'state=',
          '-p', processId.toString()
        ]);
        
        final state = stateResult.stdout.toString().trim();
        // 妫€娴嬨儴绻樼粙瀣Ц閹焦妲搁崥锕併€冪粈鍝勫讲閼宠姤妫ら崫宥呯安 (T=stopped, Z=zombie)
        return state.contains('T') || state.contains('Z');
      }
    } catch (e) {
      LogManager.logDebug('妫€娴嬭繘绋嬫棤鍝嶅簲鐘舵€佸け璐? $e', 'ProcessManager');
    }
    
    return false;
  }

  /// 妫€娴嬨儴绻樼粙瀣Ц閸氾附顒滈崷銊ㄧ箥鐞?  Future<bool> isProcessRunning(int processId) async {
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final checkResult = await pr.runExecutableArguments('powershell', [
          '-Command',
          "Get-Process -Id $processId -ErrorAction SilentlyContinue | Measure-Object | Select-Object -ExpandProperty Count"
        ]);
        return int.tryParse(checkResult.stdout.toString().trim()) == 1;
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // 閸︹晳nix缁崵绮烘稉濠忕礉妫€娴?proc/$pid閻╊喖缍嶆槸鍚︾€涙ê婀?        final processDir = Directory('/proc/$processId');
        return await processDir.exists();
      }
    } catch (e) {
      LogManager.logError('妫€娴嬨儴绻樼粙瀣Ц閸氾箒绻嶇悰灞姐亼鐠? $e', 'ProcessManager');
    }
    return false;
  }

  /// 閼惧嘲褰囨潻娑氣柤娴兼ê鍘涚痪?  Future<int?> getProcessPriority(int processId) async {
    LogManager.logInfo('閼惧嘲褰囨潻娑氣柤ID: $processId 閻ㄥ嫪绱崗鍫㈤獓', 'ProcessManager');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          "Get-CimInstance Win32_Process -Filter 'ProcessId = $processId' | Select-Object -ExpandProperty Priority"
        ]);
        return int.tryParse(result.stdout.toString().trim());
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        final reniceResult = await pr.runExecutableArguments('renice', [
          '-n',
          '0',
          '-p',
          processId.toString(),
        ]);
        // 鐟欙絾鐎絩enice鏉堟挸鍤懢宄板絿娴兼ê鍘涚痪?        final output = reniceResult.stdout.toString().trim();
        final match = RegExp(r'priority changed to (-?\d+)').firstMatch(output);
        if (match != null && match.groupCount >= 1) {
          return int.tryParse(match.group(1)!);
        }
      }
    } catch (e) {
      LogManager.logError('閼惧嘲褰囨潻娑氣柤娴兼ê鍘涚痪褍銇戠拹? $e', 'ProcessManager');
    }

    return null;
  }

  // 閸掔娀娅庨柌宥咁槻閻ㄥ嫭鏌熷▔鏇炵暰娑?

  /// 瀵搫鍩楃紒鍫燁剾鏉╂稓鈻?  Future<bool> forceTerminateProcess(int processId) async {
    LogManager.logInfo('瀵搫鍩楃紒鍫燁剾鏉╂稓鈻糏D: $processId', 'ProcessManager');

    try {
      // 妫€娴嬨儲妲搁崥锔胯礋缁崵绮洪崗鎶芥暛鏉╂稓鈻?      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('鐏忔繆鐦鍝勫煑缂佸牊顒涚化鑽ょ埠閸忔娊鏁潻娑氣柤: $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
        // 閸︹晸indows娑撳﹣濞囬悽鈮抩werShell閻ㄥ嚪top-Process -Force閸涙垝鎶?        final result = await pr.runExecutableArguments('powershell', [
          '-Command',
          'Stop-Process -Id $processId -Force -ErrorAction Stop'
        ]);
        
        LogManager.logInfo('Windows瀵搫鍩楃紒鍫燁剾鏉╂稓鈻肩紒鎾寸亯: 闁偓閸戣櫣鐖?${result.exitCode}', 'ProcessManager');
        return result.exitCode == 0;
      } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        // 閸︹晳nix缁崵绮烘稉濠佸▏閻⑩暓ill -9瀵搫鍩楃紒鍫燁剾鏉╂稓鈻?        final result = await pr.runExecutableArguments('kill', [
          '-9',
          processId.toString()
        ]);
        
        LogManager.logInfo('Unix瀵搫鍩楃紒鍫燁剾鏉╂稓鈻肩紒鎾寸亯: 闁偓閸戣櫣鐖?${result.exitCode}', 'ProcessManager');
        return result.exitCode == 0;
      }
    } catch (e) {
      LogManager.logError('瀵搫鍩楃紒鍫燁剾鏉╂稓鈻奸敊璇? $e', 'ProcessManager');
    }

    return false;
  }

  /// 设置鏉╂稓鈻兼导妯哄帥缁?  Future<bool> setProcessPriority(int processId, ProcessPriority priority) async {
    LogManager.logInfo('设置鏉╂稓鈻糏D: $processId 閻ㄥ嫪绱崗鍫㈤獓娑? $priority', 'ProcessManager');

    try {
      // 妫€娴嬨儴绻樼粙瀣Ц閸氾箑鐡ㄩ崷?      if (!await isProcessRunning(processId)) {
        LogManager.logWarning('鏉╂稓鈻糏D: $processId 娑撳秴鐡ㄩ崷銊﹀灗瀹歌尙绮撳?, 'ProcessManager');
        return false;
      }

      // 妫€娴嬨儲妲搁崥锔胯礋缁崵绮洪崗鎶芥暛鏉╂稓鈻?      if (_isSystemCriticalProcess(processId)) {
        LogManager.logWarning('鐏忔繆鐦穱顔芥暭缁崵绮洪崗鎶芥暛鏉╂稓鈻兼导妯哄帥缁? $processId', 'ProcessManager');
        return false;
      }

      if (!kIsWeb && io.Platform.isWindows) {
      return await _setWindowsProcessPriority(processId, priority);
    } else if (!kIsWeb && (io.Platform.isLinux || io.Platform.isMacOS)) {
        return await _setUnixProcessPriority(processId, priority);
      }
    } catch (e) {
      LogManager.logError('设置鏉╂稓鈻兼导妯哄帥缁狙冦亼鐠? $e', 'ProcessManager');
    }

    return false;
  }

  /// 閸︹晸indows娑撳﹨顔曠純顔跨箻缁嬪绱崗鍫㈤獓
  Future<bool> _setWindowsProcessPriority(int processId, ProcessPriority priority) async {
    try {
      // Windows娴兼ê鍘涚痪褍鐖堕柌?      final Map<ProcessPriority, int> priorityValues = {
        ProcessPriority.idle: 64,
        ProcessPriority.belowNormal: 16384,
        ProcessPriority.normal: 32,
        ProcessPriority.aboveNormal: 32768,
        ProcessPriority.high: 128,
        ProcessPriority.realtime: 256,
      };

      final priorityValue = priorityValues[priority]!;

      // 使用PowerShell设置鏉╂稓鈻兼导妯哄帥缁?      await pr.runExecutableArguments('powershell', [
        '-Command',
        "\$process = Get-Process -Id $processId; \$process.PriorityClass = [System.Diagnostics.ProcessPriorityClass]$priorityValue; \$process.PriorityClass"
      ]);

      LogManager.logInfo('成功设置Windows鏉╂稓鈻兼导妯哄帥缁?, 'ProcessManager');
      return true;
    } catch (e) {
      LogManager.logError('Windows设置鏉╂稓鈻兼导妯哄帥缁狙冦亼鐠? $e', 'ProcessManager');
      return false;
    }
  }

  /// 閸︹晳nix缁崵绮烘稉濠咁啎缂冾喛绻樼粙瀣╃喘閸忓牏楠?  Future<bool> _setUnixProcessPriority(int processId, ProcessPriority priority) async {
    try {
      // Unix娴兼ê鍘涚痪褍鈧?(nice閸?
      final Map<ProcessPriority, int> priorityValues = {
        ProcessPriority.idle: 19,      // 閺堚偓娴ｅ簼绱崗鍫㈤獓
        ProcessPriority.belowNormal: 10,
        ProcessPriority.normal: 0,
        ProcessPriority.aboveNormal: -5,
        ProcessPriority.high: -10,
        ProcessPriority.realtime: -20,  // 閺堚偓妤傛ü绱崗鍫㈤獓
      };

      final priorityValue = priorityValues[priority]!;

      // 使用renice閸涙垝鎶よ缃导妯哄帥缁?      await pr.runExecutableArguments('renice', [
        '-n',
        priorityValue.toString(),
        '-p',
        processId.toString(),
      ]);

      LogManager.logInfo('成功设置Unix鏉╂稓鈻兼导妯哄帥缁?, 'ProcessManager');
      return true;
    } catch (e) {
      LogManager.logError('Unix设置鏉╂稓鈻兼导妯哄帥缁狙冦亼鐠? $e', 'ProcessManager');
      return false;
    }
  }

  /// 閺嶈宓佹潻娑氣柤ID閼惧嘲褰囨潻娑氣柤娣団剝浼?  Future<ProcessInfo?> getProcessById(int processId) async {
    LogManager.logInfo('閼惧嘲褰囨潻娑氣柤ID: $processId 閻ㄥ嫯顕涚紒鍡曚繆閹?, 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      return processes.firstWhere(
        (process) => process.processId == processId,
        orElse: () => throw StateError('鏉╂稓鈻兼稉宥呯摠閸?),
      );
    } catch (e) {
      LogManager.logError('閼惧嘲褰囨潻娑氣柤娣団剝浼呴敊璇? $e', 'ProcessManager');
      return null;
    }
  }

  /// 閺嶈宓佹潻娑氣柤閸氬秶袨閼惧嘲褰囨潻娑氣柤閸掓銆?  Future<List<ProcessInfo>> getProcessesByName(String processName) async {
    LogManager.logInfo('閼惧嘲褰囨潻娑氣柤閸氬秶袨娑? $processName 閻ㄥ嫯绻樼粙瀣灙鐞?, 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      return processes
          .where((process) => process.processName
              .toLowerCase()
              .contains(processName.toLowerCase()))
          .toList();
    } catch (e) {
      LogManager.logError('閺嶈宓侀崥宥囆為懢宄板絿鏉╂稓鈻奸崚妤勩€冮敊璇? $e', 'ProcessManager');
      return [];
    }
  }

  /// 缂佸牊顒涢幐鍥х暰閸氬秶袨閻ㄥ嫭澧嶉張澶庣箻缁?  Future<int> terminateProcessesByName(String processName,
      {bool force = false}) async {
    LogManager.logInfo(
        '缂佸牊顒涙潻娑氣柤閸氬秶袨娑? $processName 閻ㄥ嫭澧嶉張澶庣箻缁? 瀵搫鍩? $force', 'ProcessManager');

    try {
      // 妫€娴嬨儲妲搁崥锔胯礋缁崵绮洪崗鎶芥暛鏉╂稓鈻?      if (_isSystemCriticalProcessName(processName)) {
        LogManager.logWarning('鐏忔繆鐦紒鍫燁剾缁崵绮洪崗鎶芥暛鏉╂稓鈻? $processName', 'ProcessManager');
        return 0;
      }

      final processes = await getProcessesByName(processName);
      int terminatedCount = 0;

      for (final process in processes) {
        final success = await terminateProcess(process.processId, force: force);
        if (success) {
          terminatedCount++;
        }
      }

      LogManager.logInfo(
          '成功缂佸牊顒涙禍?$terminatedCount 娑擃亜鎮曟稉?$processName 閻ㄥ嫯绻樼粙?, 'ProcessManager');
      return terminatedCount;
    } catch (e) {
      LogManager.logError('缂佸牊顒涙潻娑氣柤閸氬秳璐?$processName 閻ㄥ嫯绻樼粙瀣亼鐠? $e', 'ProcessManager');
      return 0;
    }
  }

  /// 閼惧嘲褰囩化鑽ょ埠鐠у嫭绨崡鐘垫暏閺堚偓妤傛娈慛娑擃亣绻樼粙?  Future<List<ProcessInfo>> getTopProcessesByMemoryUsage(
      {int count = 10}) async {
    LogManager.logInfo('閼惧嘲褰囬崘鍛摠閸楃姷鏁ら張鈧妯兼畱 $count 娑擃亣绻樼粙?, 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      processes.sort((a, b) => b.memoryUsageMB.compareTo(a.memoryUsageMB));

      return processes.take(count).toList();
    } catch (e) {
      LogManager.logError('閼惧嘲褰囬崘鍛摠閸楃姷鏁ら張鈧妯兼畱鏉╂稓鈻奸敊璇? $e', 'ProcessManager');
      return [];
    }
  }

  /// 閼惧嘲褰囩化鑽ょ埠鐠у嫭绨崡鐘垫暏閺堚偓妤傛娈慛娑擃亣绻樼粙瀣剁礄閹稿PU閿?  Future<List<ProcessInfo>> getTopProcessesByCpuUsage({int count = 10}) async {
    LogManager.logInfo('閼惧嘲褰嘋PU閸楃姷鏁ら張鈧妯兼畱 $count 娑擃亣绻樼粙?, 'ProcessManager');

    try {
      final processes = await getRunningProcesses();
      processes.sort((a, b) => b.cpuUsagePercent.compareTo(a.cpuUsagePercent));

      return processes.take(count).toList();
    } catch (e) {
      LogManager.logError('閼惧嘲褰嘋PU閸楃姷鏁ら張鈧妯兼畱鏉╂稓鈻奸敊璇? $e', 'ProcessManager');
      return [];
    }
  }

  /// 妫€娴嬨儲妲搁崥锔胯礋缁崵绮洪崗鎶芥暛鏉╂稓鈻?  bool _isSystemCriticalProcess(int processId) {
    // 缁崵绮洪崗鎶芥暛鏉╂稓鈻奸柅姘埗PID鏉堝啫鐨?    if (processId < 1000) {
      return true;
    }
    return false;
  }

  /// 妫€娴嬨儲妲搁崥锔胯礋缁崵绮洪崗鎶芥暛鏉╂稓鈻奸崥宥囆?  bool _isSystemCriticalProcessName(String processName) {
    final lowerName = processName.toLowerCase();
    
    // 缁崵绮洪崗鎶芥暛鏉╂稓鈻奸崥宥囆為崚妤勩€?- 閸栧懎鎯圵indows閸滃acOS閻ㄥ嫬鍙ч柨顔跨箻缁?    final criticalProcessNames = [
      // Windows缁崵绮洪崗鎶芥暛鏉╂稓鈻?      'System',
      'smss.exe',
      'csrss.exe',
      'wininit.exe',
      'services.exe',
      'lsass.exe',
      'svchost.exe',
      'explorer.exe',
      'taskmgr.exe',
      // MacOS缁崵绮洪崗鎶芥暛鏉╂稓鈻?      'launchd',
      'kernel_task',
      'launchservicesd',
      'WindowServer',
      'coreaudiod',
      'systemstats',
      'securityd',
      'discoveryd',
      'mds_stores',
      'loginwindow',
      // Linux缁崵绮洪崗鎶芥暛鏉╂稓鈻?      'init',
      'systemd',
      'udevd',
      'kernel',
      'kthreadd',
      'rcu_gp',
      'rcu_par_gp'
    ];

    return criticalProcessNames.any((name) =>
        lowerName == name.toLowerCase() ||
        lowerName.contains(name.toLowerCase().replaceAll('.exe', '')));
  }

  /// 閺嬪嫬缂撴潻娑氣柤閺嶆垹绮ㄩ弸?  Future<List<ProcessNode>> buildProcessTree() async {
    LogManager.logInfo('瀵偓婵鐎楦跨箻缁嬪鐖?, 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      final processMap = <int, ProcessInfo>{};
      final nodes = <int, ProcessNode>{};
      final rootNodes = <ProcessNode>[];

      // 閸掓稑缂撴潻娑氣柤ID閸掓媽绻樼粙瀣╀繆閹垳娈戦弰鐘茬殸
      for (final process in processes) {
        processMap[process.processId] = process;
      }

      // 閸掓稑缂撻幍鈧張澶庣箻缁嬪濡悙?      for (final process in processes) {
        nodes[process.processId] = ProcessNode(
          process: process,
          children: [],
        );
      }

      // 閺嬪嫬缂撻悥璺虹摍閸忓磭閮?      for (final process in processes) {
        final node = nodes[process.processId]!;
        
        // 閺屻儲澹橀悥鎯扮箻缁?        final parentProcess = processMap[process.parentProcessId];
        if (parentProcess != null) {
          final parentNode = nodes[process.parentProcessId];
          if (parentNode != null) {
            parentNode.children.add(node);
          } else {
            // 婵″倹鐏夐幍鍙ョ瑝閸掓壆鍩楅懞鍌滃仯閿涘奔缍旀稉鐑樼壌閼哄倻鍋?            rootNodes.add(node);
          }
        } else {
          // 没有閻栨儼绻樼粙瀣灗閻栨儼绻樼粙瀣╃瑝鐎涙ê婀敍灞肩稊娑撶儤鐗撮懞鍌滃仯
          rootNodes.add(node);
        }
      }

      // 閹稿绻樼粙濠璂閹烘帒绨?      rootNodes.sort((a, b) => a.process.processId.compareTo(b.process.processId));
      
      LogManager.logInfo('鏉╂稓鈻奸弽鎴炵€鍝勭暚閹存劧绱濋崗?{rootNodes.length}娑擃亝鐗存潻娑氣柤', 'ProcessManager');
      return rootNodes;
    } catch (e) {
      LogManager.logError('閺嬪嫬缂撴潻娑氣柤閺嶆垵銇戠拹? $e', 'ProcessManager');
      return [];
    }
  }

  /// 閼惧嘲褰囬幐鍥х暰鏉╂稓鈻奸惃鍕摍鏉╂稓鈻?  Future<List<ProcessInfo>> getChildProcesses(int parentProcessId) async {
    LogManager.logInfo('閼惧嘲褰囬悥鎯扮箻缁嬪┉D: $parentProcessId 閻ㄥ嫬鐡欐潻娑氣柤', 'ProcessManager');
    
    try {
      final processes = await getRunningProcesses();
      final childProcesses = processes
          .where((process) => process.parentProcessId == parentProcessId)
          .toList();
      
      LogManager.logInfo('閹垫儳鍩?{childProcesses.length}娑擃亜鐡欐潻娑氣柤', 'ProcessManager');
      return childProcesses;
    } catch (e) {
      LogManager.logError('閼惧嘲褰囩€涙劘绻樼粙瀣亼鐠? $e', 'ProcessManager');
      return [];
    }
  }

  /// 闁帒缍婄紒鍫燁剾鏉╂稓鈻奸崣濠傚従閹碘偓閺堝鐡欐潻娑氣柤
  Future<int> terminateProcessTree(int processId, {bool force = false}) async {
    LogManager.logInfo('闁帒缍婄紒鍫燁剾鏉╂稓鈻奸弽鎴礉閺嶇绻樼粙濠璂: $processId, 瀵搫鍩? $force', 'ProcessManager');
    
    int terminatedCount = 0;
    
    try {
      // 妫ｆ牕鍘涢懢宄板絿閹碘偓閺堝鐡欐潻娑氣柤
      final childProcesses = await getChildProcesses(processId);
      
      // 闁帒缍婄紒鍫燁剾鐎涙劘绻樼粙?      for (final childProcess in childProcesses) {
        terminatedCount += await terminateProcessTree(childProcess.processId, force: force);
      }
      
      // 閺堚偓閸氬海绮撳銏㈠煑鏉╂稓鈻?      final success = await terminateProcess(processId, force: force);
      if (success) {
        terminatedCount++;
      }
      
      LogManager.logInfo('鏉╂稓鈻奸弽鎴犵矒濮濄垹鐣幋鎰剁礉閸忚京绮撳?terminatedCount娑擃亣绻樼粙?, 'ProcessManager');
      return terminatedCount;
    } catch (e) {
      LogManager.logError('缂佸牊顒涙潻娑氣柤閺嶆垵銇戠拹? $e', 'ProcessManager');
      return terminatedCount;
    }
  }
}
\n\n

