# SysMaster-Pro API 鏂囨。 - 鏈嶅姟灞?
**鏇存柊鏃ユ湡**: 2026-01-07 16:33
**鐗堟湰**: 1.1.0
**閫傜敤鑼冨洿**: SysMaster-Pro 椤圭洰鏈嶅姟灞?API

## 姒傝堪

SysMaster-Pro 鏈嶅姟灞傛彁渚涗簡绯荤粺鎬ц兘鐩戞帶銆佺綉缁滅洃鎺с€佺鐩樼┖闂村垎鏋愮瓑鏍稿績鍔熻兘鐨?API 鎺ュ彛銆傛湰鏂囨。璇︾粏鎻忚堪浜嗗悇涓湇鍔＄被鐨勬帴鍙ｅ畾涔夈€佷娇鐢ㄦ柟娉曞拰鍙傛暟璇存槑锛屾棬鍦ㄥ府鍔╁紑鍙戜汉鍛樼悊瑙ｅ拰浣跨敤杩欎簺鏈嶅姟銆?
## 鏈嶅姟鍒楄〃

| 鏈嶅姟鍚嶇О                      | 鎻忚堪             | 涓昏鍔熻兘                               |
| ----------------------------- | ---------------- | -------------------------------------- |
| **PerformanceMonitor**        | 鎬ц兘鐩戞帶鏈嶅姟     | 瀹炴椂鐩戞帶绯荤粺 CPU銆佸唴瀛樸€佺鐩樸€佺綉缁滃拰 GPU 鎬ц兘 |
| **NetworkMonitorService**     | 缃戠粶鐩戞帶鏈嶅姟     | 鐩戞帶缃戠粶閫熷害銆佹祦閲忋€佽繛鎺ュ拰閫傞厤鍣?      |
| **DiskAnalyzerService**       | 纾佺洏绌洪棿鍒嗘瀽鏈嶅姟 | 鍒嗘瀽纾佺洏绌洪棿浣跨敤鎯呭喌锛屽畾浣嶅ぇ鏂囦欢       |
| **ProcessManagerService**     | 杩涚▼绠＄悊鏈嶅姟     | 绠＄悊绯荤粺杩涚▼锛屾煡鐪嬪拰缁撴潫杩涚▼           |
| **SystemInfoService**         | 绯荤粺淇℃伅鏈嶅姟     | 鑾峰彇绯荤粺纭欢鍜岃蒋浠朵俊鎭?                |
| **SettingsService**           | 璁剧疆绠＄悊鏈嶅姟     | 绠＄悊搴旂敤璁剧疆锛屾敮鎸佽缃殑鍔犺浇銆佷繚瀛樺拰閲嶇疆 |
| **LogManager**                | 鏃ュ織绠＄悊鏈嶅姟     | 缁熶竴绠＄悊绯荤粺鏃ュ織璁板綍                   |

## 1. PerformanceMonitor

### 1.1 姒傝堪

鎬ц兘鐩戞帶鏈嶅姟锛岀敤浜庡疄鏃剁洃鎺х郴缁?CPU銆佸唴瀛樸€佺鐩樸€佺綉缁滃拰 GPU 鎬ц兘銆?
### 1.2 绫诲畾涔?
```dart
class PerformanceMonitor {
  // 宸ュ巶鏋勯€犲嚱鏁帮紝瀹炵幇鍗曚緥妯″紡
  factory PerformanceMonitor()

  // 鎬ц兘鏁版嵁娴侊紝鐢ㄤ簬骞挎挱鎬ц兘鏁版嵁
  Stream<CpuPerformanceData> get cpuDataStream
  Stream<MemoryPerformanceData> get memoryDataStream
  Stream<DiskPerformanceData> get diskDataStream
  Stream<NetworkPerformanceData> get networkDataStream
  Stream<GpuPerformanceData> get gpuDataStream

  // 鏂规硶
  Future<void> initialize({int updateInterval = 1000})
  Future<void> startMonitoring()
  Future<void> stopMonitoring()
  Future<void> setUpdateInterval(int milliseconds)
  Future<void> clearHistory()
  List<CpuPerformanceData> getCpuHistory()
  List<MemoryPerformanceData> getMemoryHistory()
  List<DiskPerformanceData> getDiskHistory()
  List<NetworkPerformanceData> getNetworkHistory()
  Future<void> close()
}
```

### 1.3 鏂规硶璇存槑

#### initialize({int updateInterval = 1000})

**鍔熻兘**: 鍒濆鍖栨€ц兘鐩戞帶鍣紝璁剧疆鏇存柊闂撮殧銆?
**鍙傛暟**:

- `updateInterval`: `int` - 鎬ц兘鏁版嵁鏇存柊闂撮殧锛堟绉掞紝榛樿锛?000ms锛?
**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
final performanceMonitor = PerformanceMonitor();
// 榛樿姣忕鏇存柊涓€娆?await performanceMonitor.initialize();

// 鑷畾涔夋洿鏂伴棿闅斾负 500ms
await performanceMonitor.initialize(updateInterval: 500);
```

#### startMonitoring()

**鍔熻兘**: 寮€濮嬫€ц兘鐩戞帶銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
await performanceMonitor.startMonitoring();
```

#### stopMonitoring()

**鍔熻兘**: 鍋滄鎬ц兘鐩戞帶銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
await performanceMonitor.stopMonitoring();
```

#### setUpdateInterval(int milliseconds)

**鍔熻兘**: 璁剧疆鎬ц兘鏁版嵁鏇存柊闂撮殧銆?
**鍙傛暟**:

- `milliseconds`: `int` - 鏇存柊闂撮殧锛堟绉掞級

**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
await performanceMonitor.setUpdateInterval(2000);
```

#### clearHistory()

**鍔熻兘**: 娓呴櫎鎬ц兘鍘嗗彶鏁版嵁銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
await performanceMonitor.clearHistory();
```

#### getCpuHistory()

**鍔熻兘**: 鑾峰彇 CPU 鎬ц兘鍘嗗彶鏁版嵁銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `List<CpuPerformanceData>` - CPU 鎬ц兘鍘嗗彶鏁版嵁鍒楄〃

**绀轰緥**:

```dart
final cpuHistory = performanceMonitor.getCpuHistory();
print('CPU 鍘嗗彶鏁版嵁鏉℃暟: ${cpuHistory.length}');
```

#### close()

**鍔熻兘**: 鍏抽棴鎬ц兘鐩戞帶鍣紝閲婃斁璧勬簮銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
await performanceMonitor.close();
```

## 2. NetworkMonitorService

### 2.1 姒傝堪

缃戠粶鐩戞帶鏈嶅姟锛岀敤浜庣洃鎺х綉缁滈€熷害銆佹祦閲忋€佽繛鎺ュ拰閫傞厤鍣ㄣ€?
### 2.2 绫诲畾涔?
```dart
class NetworkMonitorService {
  // 宸ュ巶鏋勯€犲嚱鏁?  factory NetworkMonitorService()

  // 缃戠粶閫熷害娴?  Stream<NetworkSpeed> get networkSpeedStream

  // 鏂规硶
  Future<NetworkSpeed> getNetworkSpeed()
  Future<NetworkTraffic> getNetworkTraffic(TimeRange range)
  Future<List<NetworkConnection>> getNetworkConnections()
  Future<List<NetworkAdapter>> getNetworkAdapters()
  Future<bool> closeConnection(NetworkConnection connection)
  Future<bool> setAdapterEnabled(String adapterId, bool enabled)
  void startMonitoring()
  void stopMonitoring()
  void dispose()
}
```

### 2.3 鏂规硶璇存槑

#### getNetworkSpeed()

**鍔熻兘**: 鑾峰彇褰撳墠缃戠粶閫熷害銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<NetworkSpeed>` - 缃戠粶閫熷害瀵硅薄锛屽寘鍚細

- `downloadSpeed`: int - 涓嬭浇閫熷害锛圞B/s锛?- `uploadSpeed`: int - 涓婁紶閫熷害锛圞B/s锛?- `timestamp`: DateTime - 鏃堕棿鎴?
**绀轰緥**:

```dart
final networkMonitor = NetworkMonitorService();
final speed = await networkMonitor.getNetworkSpeed();
print('涓嬭浇閫熷害: ${speed.downloadSpeed} KB/s');
print('涓婁紶閫熷害: ${speed.uploadSpeed} KB/s');
```

#### getNetworkTraffic(TimeRange range)

**鍔熻兘**: 鑾峰彇鎸囧畾鏃堕棿鑼冨洿鐨勭綉缁滄祦閲忕粺璁°€?
**鍙傛暟**:

- `range`: `TimeRange` - 鏃堕棿鑼冨洿鏋氫妇鍊?
**杩斿洖鍊?*: `Future<NetworkTraffic>` - 缃戠粶娴侀噺瀵硅薄锛屽寘鍚細

- `totalDownload`: int - 鎬讳笅杞芥祦閲忥紙瀛楄妭锛?- `totalUpload`: int - 鎬讳笂浼犳祦閲忥紙瀛楄妭锛?- `timestamp`: DateTime - 鏃堕棿鎴?
**绀轰緥**:

```dart
final traffic = await networkMonitor.getNetworkTraffic(TimeRange.lastHour);
print('鎬讳笅杞芥祦閲? ${traffic.totalDownload} 瀛楄妭');
print('鎬讳笂浼犳祦閲? ${traffic.totalUpload} 瀛楄妭');
```

#### getNetworkConnections()

**鍔熻兘**: 鑾峰彇褰撳墠绯荤粺缃戠粶杩炴帴鍒楄〃銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<List<NetworkConnection>>` - 缃戠粶杩炴帴鍒楄〃

**绀轰緥**:

```dart
final connections = await networkMonitor.getNetworkConnections();
for (final connection in connections) {
  print('杩炴帴: ${connection.localIp}:${connection.localPort} -> ${connection.remoteIp}:${connection.remotePort}');
}
```

#### getNetworkAdapters()

**鍔熻兘**: 鑾峰彇褰撳墠绯荤粺缃戠粶閫傞厤鍣ㄥ垪琛ㄣ€?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<List<NetworkAdapter>>` - 缃戠粶閫傞厤鍣ㄥ垪琛?
**绀轰緥**:

```dart
final adapters = await networkMonitor.getNetworkAdapters();
for (final adapter in adapters) {
  print('閫傞厤鍣? ${adapter.name} - ${adapter.description}');
}
```

## 3. DiskAnalyzerService

### 3.1 姒傝堪

纾佺洏鍒嗘瀽鏈嶅姟锛岀敤浜庣洰褰曞垎鏋愩€佹枃浠舵壂鎻忋€侀噸澶嶆枃浠舵煡鎵惧拰鏂囦欢绫诲瀷鍒嗘瀽銆?
### 3.2 绫诲畾涔?
```dart
// 纾佺洏鍒嗘瀽鎿嶄綔鐨勮繘搴﹀洖璋?typedef ProgressCallback = void Function(int current, int total, String status);

class DiskAnalyzerService {
  // 宸ュ巶鏋勯€犲嚱鏁帮紝瀹炵幇鍗曚緥妯″紡
  factory DiskAnalyzerService()

  // 鏂规硶
  Future<DirectorySizeInfo> analyzeDirectory(String directoryPath, {ProgressCallback? progressCallback})
  Future<List<LargeFile>> findLargeFiles(String directoryPath, int minSize, {ProgressCallback? progressCallback})
  Future<List<DuplicateFileGroup>> findDuplicateFiles(String directoryPath, {ProgressCallback? progressCallback})
  Future<List<FileTypeDistribution>> analyzeFileTypes(String directoryPath, {ProgressCallback? progressCallback})
}
```

### 3.3 鏂规硶璇存槑

#### analyzeDirectory(String directoryPath, {ProgressCallback? progressCallback})

**鍔熻兘**: 鍒嗘瀽鐩綍澶у皬鍜岀粨鏋勩€?
**鍙傛暟**:

- `directoryPath`: `String` - 瑕佸垎鏋愮殑鐩綍璺緞
- `progressCallback`: `ProgressCallback?` - 杩涘害鍥炶皟鍑芥暟锛堝彲閫夛級

**杩斿洖鍊?*: `Future<DirectorySizeInfo>` - 鐩綍澶у皬鍜岀粨鏋勪俊鎭?
**绀轰緥**:

```dart
final diskAnalyzer = DiskAnalyzerService();
final directoryInfo = await diskAnalyzer.analyzeDirectory('C:\\Program Files',
  progressCallback: (current, total, status) {
    print('鍒嗘瀽杩涘害: $current/$total - $status');
  }
);
print('鐩綍澶у皬: ${directoryInfo.size} 瀛楄妭');
```

#### findLargeFiles(String directoryPath, int minSize, {ProgressCallback? progressCallback})

**鍔熻兘**: 鏌ユ壘澶ф枃浠躲€?
**鍙傛暟**:

- `directoryPath`: `String` - 瑕佹壂鎻忕殑鐩綍璺緞
- `minSize`: `int` - 澶ф枃浠剁殑鏈€灏忓ぇ灏忥紙瀛楄妭锛?- `progressCallback`: `ProgressCallback?` - 杩涘害鍥炶皟鍑芥暟锛堝彲閫夛級

**杩斿洖鍊?*: `Future<List<LargeFile>>` - 澶ф枃浠跺垪琛?
**绀轰緥**:

```dart
final diskAnalyzer = DiskAnalyzerService();
// 鏌ユ壘澶т簬100MB鐨勬枃浠?final largeFiles = await diskAnalyzer.findLargeFiles('C:\\', 100 * 1024 * 1024);
for (final file in largeFiles) {
  print('澶ф枃浠? ${file.name} - ${file.size} 瀛楄妭');
}
```

#### findDuplicateFiles(String directoryPath, {ProgressCallback? progressCallback})

**鍔熻兘**: 鏌ユ壘閲嶅鏂囦欢銆?
**鍙傛暟**:

- `directoryPath`: `String` - 瑕佹壂鎻忕殑鐩綍璺緞
- `progressCallback`: `ProgressCallback?` - 杩涘害鍥炶皟鍑芥暟锛堝彲閫夛級

**杩斿洖鍊?*: `Future<List<DuplicateFileGroup>>` - 閲嶅鏂囦欢缁勫垪琛?
**绀轰緥**:

```dart
final diskAnalyzer = DiskAnalyzerService();
final duplicateFiles = await diskAnalyzer.findDuplicateFiles('D:\\Pictures');
for (final group in duplicateFiles) {
  print('閲嶅鏂囦欢缁?(${group.size} 瀛楄妭):');
  for (final file in group.files) {
    print('  - ${file.path}');
  }
}
```

#### analyzeFileTypes(String directoryPath, {ProgressCallback? progressCallback})

**鍔熻兘**: 鍒嗘瀽鏂囦欢绫诲瀷鍒嗗竷銆?
**鍙傛暟**:

- `directoryPath`: `String` - 瑕佸垎鏋愮殑鐩綍璺緞
- `progressCallback`: `ProgressCallback?` - 杩涘害鍥炶皟鍑芥暟锛堝彲閫夛級

**杩斿洖鍊?*: `Future<List<FileTypeDistribution>>` - 鏂囦欢绫诲瀷鍒嗗竷鍒楄〃

**绀轰緥**:

```dart
final diskAnalyzer = DiskAnalyzerService();
final fileTypes = await diskAnalyzer.analyzeFileTypes('C:\\Users\\User');
for (final type in fileTypes) {
  print('鏂囦欢绫诲瀷: ${type.extension} - ${type.totalSize} 瀛楄妭 (${type.count} 涓枃浠?');
}
```

## 4. ProcessManagerService

### 4.1 姒傝堪

杩涚▼绠＄悊鏈嶅姟锛岀敤浜庣鐞嗙郴缁熻繘绋嬶紝鏌ョ湅銆佺粨鏉熴€佹殏鍋滃拰鎭㈠杩涚▼锛屼互鍙婅皟鏁磋繘绋嬩紭鍏堢骇銆?
### 4.2 绫诲畾涔?
```dart
class ProcessManagerService {
  // 宸ュ巶鏋勯€犲嚱鏁帮紝瀹炵幇鍗曚緥妯″紡
  factory ProcessManagerService()

  // 鏂规硶
  Future<List<ProcessInfo>> getProcesses()
  Future<bool> terminateProcess(int pid, bool force)
  Future<bool> setProcessPriority(int pid, ProcessPriority priority)
  Future<bool> suspendProcess(int pid)
  Future<bool> resumeProcess(int pid)
}
```

### 4.3 鏂规硶璇存槑

#### getProcesses()

**鍔熻兘**: 鑾峰彇褰撳墠绯荤粺杩涚▼鍒楄〃銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<List<ProcessInfo>>` - 杩涚▼淇℃伅鍒楄〃

**绀轰緥**:

```dart
final processManager = ProcessManagerService();
final processes = await processManager.getProcesses();
for (final process in processes) {
  print('杩涚▼: ${process.name} - PID: ${process.pid} - CPU: ${process.cpuUsage}%');
}
```

#### terminateProcess(int pid, bool force)

**鍔熻兘**: 缁撴潫鎸囧畾 PID 鐨勮繘绋嬨€?
**鍙傛暟**:

- `pid`: `int` - 杩涚▼ ID
- `force`: `bool` - 鏄惁寮哄埗缁堟

**杩斿洖鍊?*: `Future<bool>` - 缁撴潫杩涚▼鏄惁鎴愬姛

**绀轰緥**:

```dart
// 姝ｅ父缁堟杩涚▼
final success = await processManager.terminateProcess(1234, false);
print('缁撴潫杩涚▼: ${success ? '鎴愬姛' : '澶辫触'}');

// 寮哄埗缁堟杩涚▼
final forceSuccess = await processManager.terminateProcess(5678, true);
print('寮哄埗缁撴潫杩涚▼: ${forceSuccess ? '鎴愬姛' : '澶辫触'}');
```

#### setProcessPriority(int pid, ProcessPriority priority)

**鍔熻兘**: 璁剧疆鎸囧畾 PID 杩涚▼鐨勪紭鍏堢骇銆?
**鍙傛暟**:

- `pid`: `int` - 杩涚▼ ID
- `priority`: `ProcessPriority` - 杩涚▼浼樺厛绾э紙鏋氫妇鍊硷級

**杩斿洖鍊?*: `Future<bool>` - 璁剧疆浼樺厛绾ф槸鍚︽垚鍔?
**绀轰緥**:

```dart
// 璁剧疆杩涚▼浼樺厛绾т负楂?final prioritySuccess = await processManager.setProcessPriority(1234, ProcessPriority.high);
print('璁剧疆杩涚▼浼樺厛绾? ${prioritySuccess ? '鎴愬姛' : '澶辫触'}');
```

#### suspendProcess(int pid)

**鍔熻兘**: 鏆傚仠鎸囧畾 PID 鐨勮繘绋嬨€?
**鍙傛暟**:

- `pid`: `int` - 杩涚▼ ID

**杩斿洖鍊?*: `Future<bool>` - 鏆傚仠杩涚▼鏄惁鎴愬姛

**绀轰緥**:

```dart
final suspendSuccess = await processManager.suspendProcess(1234);
print('鏆傚仠杩涚▼: ${suspendSuccess ? '鎴愬姛' : '澶辫触'}');
```

#### resumeProcess(int pid)

**鍔熻兘**: 鎭㈠鎸囧畾 PID 鐨勮繘绋嬨€?
**鍙傛暟**:

- `pid`: `int` - 杩涚▼ ID

**杩斿洖鍊?*: `Future<bool>` - 鎭㈠杩涚▼鏄惁鎴愬姛

**绀轰緥**:

```dart
final resumeSuccess = await processManager.resumeProcess(1234);
print('鎭㈠杩涚▼: ${resumeSuccess ? '鎴愬姛' : '澶辫触'}');
```

## 5. SystemInfoService

### 5.1 姒傝堪

绯荤粺淇℃伅鏈嶅姟锛岀敤浜庤幏鍙栫郴缁熷熀纭€淇℃伅銆侀厤缃俊鎭拰绯荤粺鍋ュ悍鐘舵€併€?
### 5.2 绫诲畾涔?
```dart
class SystemInfoService {
  // 宸ュ巶鏋勯€犲嚱鏁帮紝瀹炵幇鍗曚緥妯″紡
  factory SystemInfoService()

  // 鏂规硶
  Future<Map<String, dynamic>> getSystemOverview()
  Future<List<DiskInfo>> getDisks()
  Future<Map<String, dynamic>> getSystemHealth()
  Future<DateTime> getBootTime()
  Future<Duration> getUptime()
}
```

### 5.3 鏂规硶璇存槑

#### getSystemOverview()

**鍔熻兘**: 鑾峰彇绯荤粺姒傝淇℃伅锛屽寘鎷搷浣滅郴缁熷悕绉般€佺増鏈俊鎭拰杩愯鏃堕棿銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<Map<String, dynamic>>` - 绯荤粺姒傝淇℃伅

**绀轰緥**:

```dart
final systemInfoService = SystemInfoService();
final systemOverview = await systemInfoService.getSystemOverview();
print('鎿嶄綔绯荤粺: ${systemOverview['osName']} ${systemOverview['osVersion']}');
print('鏋舵瀯: ${systemOverview['architecture']}');
print('杩愯鏃堕棿: ${systemOverview['uptime']}');
```

#### getDisks()

**鍔熻兘**: 鑾峰彇纾佺洏淇℃伅鍒楄〃锛屽寘鎷墍鏈夐€昏緫纾佺洏鐨勮缁嗕俊鎭紝濡傚閲忋€佷娇鐢ㄦ儏鍐电瓑銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<List<DiskInfo>>` - 纾佺洏淇℃伅鍒楄〃

**绀轰緥**:

```dart
final systemInfoService = SystemInfoService();
final disks = await systemInfoService.getDisks();
for (final disk in disks) {
  print('纾佺洏: ${disk.driveLetter} - 宸茬敤: ${disk.usedSize} / 鎬诲閲? ${disk.totalSize}');
}
```

#### getSystemHealth()

**鍔熻兘**: 鑾峰彇绯荤粺鍋ュ悍鐘舵€侊紝鍖呮嫭 CPU 娓╁害銆侀鎵囬€熷害鍜岀數姹犵姸鎬併€?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<Map<String, dynamic>>` - 绯荤粺鍋ュ悍鐘舵€佷俊鎭?
**绀轰緥**:

```dart
final systemInfoService = SystemInfoService();
final health = await systemInfoService.getSystemHealth();
print('CPU娓╁害: ${health['cpuTemperature']}掳C (${health['cpuTemperatureStatus']})');
print('椋庢墖閫熷害: ${health['fanSpeed']} RPM (${health['fanSpeedStatus']})');
print('鐢垫睜: ${health['batteryLevel']}% (${health['batteryStatus']})');
```

#### getBootTime()

**鍔熻兘**: 鑾峰彇绯荤粺鍚姩鏃堕棿锛岃繑鍥炵郴缁熸渶鍚庝竴娆″惎鍔ㄧ殑鏃堕棿銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<DateTime>` - 绯荤粺鍚姩鏃堕棿

**绀轰緥**:

```dart
final systemInfoService = SystemInfoService();
final bootTime = await systemInfoService.getBootTime();
print('绯荤粺鍚姩鏃堕棿: $bootTime');
```

#### getUptime()

**鍔熻兘**: 鑾峰彇绯荤粺杩愯鏃堕棿锛岃繑鍥炵郴缁熶粠鍚姩鍒扮幇鍦ㄧ殑杩愯鏃堕暱銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<Duration>` - 绯荤粺杩愯鏃堕暱

**绀轰緥**:

```dart
final systemInfoService = SystemInfoService();
final uptime = await systemInfoService.getUptime();
print('绯荤粺杩愯鏃堕棿: ${uptime.inHours}灏忔椂 ${uptime.inMinutes % 60}鍒嗛挓');
```

## 6. LogManager

### 6.1 姒傝堪

鏃ュ織绠＄悊鏈嶅姟锛岀敤浜庣粺涓€绠＄悊绯荤粺鏃ュ織璁板綍銆?
### 6.2 绫诲畾涔?
```dart
class LogManager {
  // 鏋勯€犲嚱鏁?  LogManager()

  // 鏂规硶
  Future<void> logInfo(String message, String tag)
  Future<void> logError(String message, String tag)
}
```

### 6.3 鏂规硶璇存槑

#### logInfo(String message, String tag)

**鍔熻兘**: 璁板綍淇℃伅绾у埆鐨勬棩蹇椼€?
**鍙傛暟**:

- `message`: `String` - 鏃ュ織娑堟伅
- `tag`: `String` - 鏃ュ織鏍囩

**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
final logManager = LogManager();
await logManager.logInfo('搴旂敤鍚姩', 'main.dart');
```

#### logError(String message, String tag)

**鍔熻兘**: 璁板綍閿欒绾у埆鐨勬棩蹇椼€?
**鍙傛暟**:

- `message`: `String` - 鏃ュ織娑堟伅
- `tag`: `String` - 鏃ュ織鏍囩

**杩斿洖鍊?*: `Future<void>`

**绀轰緥**:

```dart
final logManager = LogManager();
await logManager.logError('搴旂敤鍒濆鍖栧け璐?, 'main.dart');
```

## 7. SettingsService

### 7.1 姒傝堪

璁剧疆绠＄悊鏈嶅姟锛岀敤浜庣鐞嗗簲鐢ㄨ缃殑鍔犺浇銆佷繚瀛樺拰閲嶇疆銆?
### 7.2 绫诲畾涔?
```dart
class SettingsService {
  // 宸ュ巶鏋勯€犲嚱鏁帮紝瀹炵幇鍗曚緥妯″紡
  factory SettingsService()

  // 鏂规硶
  Future<AppSettings> loadSettings()
  Future<bool> saveSettings(AppSettings settings)
  Future<bool> resetSettings()
  Future<bool> settingsFileExists()
  Future<int> getSettingsFileSize()
}
```

### 7.3 鏂规硶璇存槑

#### loadSettings()

**鍔熻兘**: 鍔犺浇搴旂敤璁剧疆锛屼粠鏂囦欢涓鍙栬缃暟鎹€?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<AppSettings>` - 搴旂敤璁剧疆瀵硅薄

**绀轰緥**:

```dart
final settingsService = SettingsService();
final settings = await settingsService.loadSettings();
print('鑷姩鍚姩: ${settings.autoStart}');
```

#### saveSettings(AppSettings settings)

**鍔熻兘**: 淇濆瓨搴旂敤璁剧疆鍒版枃浠躲€?
**鍙傛暟**:

- `settings`: `AppSettings` - 瑕佷繚瀛樼殑搴旂敤璁剧疆瀵硅薄

**杩斿洖鍊?*: `Future<bool>` - 淇濆瓨鏄惁鎴愬姛

**绀轰緥**:

```dart
final settingsService = SettingsService();
final newSettings = AppSettings.defaultSettings().copyWith(autoStart: true);
final success = await settingsService.saveSettings(newSettings);
print('淇濆瓨璁剧疆: ${success ? '鎴愬姛' : '澶辫触'}');
```

#### resetSettings()

**鍔熻兘**: 閲嶇疆搴旂敤璁剧疆涓洪粯璁ゅ€笺€?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<bool>` - 閲嶇疆鏄惁鎴愬姛

**绀轰緥**:

```dart
final settingsService = SettingsService();
final success = await settingsService.resetSettings();
print('閲嶇疆璁剧疆: ${success ? '鎴愬姛' : '澶辫触'}');
```

#### settingsFileExists()

**鍔熻兘**: 妫€鏌ヨ缃枃浠舵槸鍚﹀瓨鍦ㄣ€?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<bool>` - 璁剧疆鏂囦欢鏄惁瀛樺湪

**绀轰緥**:

```dart
final settingsService = SettingsService();
final exists = await settingsService.settingsFileExists();
print('璁剧疆鏂囦欢瀛樺湪: $exists');
```

#### getSettingsFileSize()

**鍔熻兘**: 鑾峰彇璁剧疆鏂囦欢澶у皬銆?
**鍙傛暟**: 鏃?
**杩斿洖鍊?*: `Future<int>` - 璁剧疆鏂囦欢澶у皬锛堝瓧鑺傦級

**绀轰緥**:

```dart
final settingsService = SettingsService();
final size = await settingsService.getSettingsFileSize();
print('璁剧疆鏂囦欢澶у皬: $size 瀛楄妭');
```

## 8. 鏈嶅姟浣跨敤鏈€浣冲疄璺?
### 8.1 鍗曚緥妯″紡

鎵€鏈夋湇鍔＄被閮藉疄鐜颁簡鍗曚緥妯″紡锛屼娇鐢ㄥ伐鍘傛瀯閫犲嚱鏁拌幏鍙栧疄渚嬶細

```dart
// 姝ｇ‘浣跨敤鏂瑰紡
final performanceMonitor = PerformanceMonitor();
final networkMonitor = NetworkMonitorService();
final settingsService = SettingsService();
```

### 8.2 璧勬簮绠＄悊

鏈嶅姟绫绘彁渚涗簡璧勬簮閲婃斁鏂规硶锛岀敤浜庨噴鏀捐祫婧愶紝閬垮厤鍐呭瓨娉勬紡锛?
```dart
// 鍦ㄧ粍浠堕攢姣佹椂璋冪敤
@override
void dispose() {
  performanceMonitor.close();
  networkMonitor.dispose();
  super.dispose();
}
```

### 8.3 娴佽闃呯鐞?
瀵逛簬杩斿洖 Stream 鐨勬柟娉曪紝搴旀纭鐞嗚闃咃細

```dart
StreamSubscription? _cpuSubscription;

// 璁㈤槄娴?_cpuSubscription = performanceMonitor.cpuDataStream.listen((data) {
  // 澶勭悊CPU鎬ц兘鏁版嵁
});

// 鍙栨秷璁㈤槄
_cpuSubscription?.cancel();
```

## 9. 璺ㄥ钩鍙板吋瀹规€?
鎵€鏈夋湇鍔￠兘瀹炵幇浜嗚法骞冲彴鍏煎鎬э紝浣跨敤鏉′欢缂栬瘧澶勭悊涓嶅悓骞冲彴鐨勫疄鐜帮細

```dart
if (Platform.isWindows) {
  // Windows 鐗瑰畾瀹炵幇
} else {
  // 闈?Windows 骞冲彴榛樿瀹炵幇
}
```

## 10. 閿欒澶勭悊

鎵€鏈夋湇鍔℃柟娉曢兘鍖呭惈閿欒澶勭悊锛岀‘淇濆湪鍙戠敓寮傚父鏃惰繑鍥炲悎鐞嗙殑榛樿鍊硷紝涓嶄細瀵艰嚧搴旂敤宕╂簝锛?
```dart
try {
  // 瀹炵幇閫昏緫
} catch (e) {
  // 閿欒澶勭悊
  return defaultValue;
}
```

## 11. 鐗堟湰鍏煎鎬?
| API 鐗堟湰 | 鏀寔鐨?SysMaster-Pro 鐗堟湰 |
| -------- | ------------------------- |
| 1.1.0    | 1.0.17 鍙婁互涓?           |
| 1.0.0    | 1.1.0+1 鍙婁互涓?           |

## 12. 鍙樻洿璁板綍

| 鐗堟湰  | 鏃ユ湡       | 鍙樻洿鍐呭                        |
| ----- | ---------- | ------------------------------- |
| 1.1.0 | 2026-01-09 | 鏇存柊API鏂囨。锛屾坊鍔燬ettingsService锛屼慨姝erformanceMonitor瀹氫箟 |
| 1.0.0 | 2025-12-31 | 鍒濆鐗堟湰锛屽寘鍚牳蹇冩湇鍔?API 鏂囨。 |

## 13. 鑱旂郴鏂瑰紡

濡傛湁 API 鐩稿叧闂鎴栧缓璁紝璇烽€氳繃浠ヤ笅鏂瑰紡鍙嶉锛?
- **GitHub Issues**: [https://github.com/sutchan/SysMaster-Pro/issues](https://github.com/sutchan/SysMaster-Pro/issues)
- **鐢靛瓙閭欢**: dev@sysmaster.pro

## 14. 璁稿彲璇?
鏈?API 鏂囨。閲囩敤 [MIT 璁稿彲璇乚(https://opensource.org/licenses/MIT) 鍙戝竷銆?
---

**SysMaster-Pro API 鏂囨。** - 璁╁紑鍙戞洿绠€鍗曘€佹洿楂樻晥锛?
