// CIM（PowerShell Get-CimInstance）数值单位换算纯函数。
//
// 背景：系统信息 / 内存监控等模块从 CIM 读取的容量字段单位为 KB、
// 频率字段单位为 MHz，若在各调用点自行换算，极易漏乘或错乘
// （曾有 `x ?? 0 * 1024` 因运算符优先级导致数值偏差 1024 倍）。
// 统一在此处换算，便于单测覆盖与复用。

/// CIM 容量字段（KB 字符串，如 `TotalVisibleMemorySize`）→ 字节。
///
/// 缺失或非数字时返回 0，不抛异常。
int kbToBytes(String? kb) => (int.tryParse(kb ?? '0') ?? 0) * 1024;

/// CIM 频率字段（MHz 字符串，如 `Win32_Processor.MaxClockSpeed`）→ GHz。
///
/// 缺失或非数字时返回 0，不抛异常。
double mhzToGhz(String? mhz) => (int.tryParse(mhz ?? '0') ?? 0) / 1000;
