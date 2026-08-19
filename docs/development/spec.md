# 寮€鍙戣鑼冩枃妗?**鏂囨。鐗堟湰**: 1.5.0
**鏇存柊鏃ユ湡**: 2026-08-19
**浣滆€?*: Sut
**瀵瑰簲搴旂敤鐗堟湰**: 1.6.6

## 1. 浠ｇ爜瑙勮寖

### 1.1 Dart 浠ｇ爜瑙勮寖

#### 1.1.1 浠ｇ爜鏍煎紡
- 缂╄繘浣跨敤 2 涓┖鏍?- 姣忚涓嶈秴杩?80 涓瓧绗?- 鏂规硶鍙傛暟瓒呰繃 3 涓椂锛屾瘡琛屼竴涓弬鏁?- 浠ｇ爜鍧椾娇鐢ㄥぇ鎷彿锛屽嵆浣垮彧鏈変竴琛屼唬鐮?- 鎿嶄綔绗﹀墠鍚庡姞绌烘牸

**绀轰緥**:
```dart
class PerformanceMonitor {
  final int _refreshInterval;
  late Timer _timer;
  PerformanceMonitor(this._refreshInterval);
  Future&lt;void&gt; startMonitoring() async {
    // 鍒濆鍖栬祫婧?    await _initializeResources();
    // 鍚姩瀹氭椂鍣?    _timer = Timer.periodic(
      Duration(seconds: _refreshInterval),
      (_) =&gt; _collectPerformanceData(),
    );
  }
  void _collectPerformanceData() {
    // 鏀堕泦 CPU 鏁版嵁
    _collectCpuData();
    // 鏀堕泦鍐呭瓨鏁版嵁
    _collectMemoryData();
  }
}
```

#### 1.1.2 鍛藉悕瑙勮寖
- **绫诲悕**: 浣跨敤澶ч┘宄板懡鍚嶆硶锛圲pperCamelCase锛?  ```dart
  class SystemCleanup {
    // 绫诲疄鐜?  }
  ```
- **鏂规硶鍚?鍑芥暟鍚?*: 浣跨敤灏忛┘宄板懡鍚嶆硶锛坙owerCamelCase锛?  ```dart
  void optimizeMemory() {
    // 鏂规硶瀹炵幇
  }
  ```
- **绉佹湁鏂规硶/鍙橀噺**: 浠ヤ笅鍒掔嚎寮€澶?  ```dart
  void _privateMethod() {
    // 绉佹湁鏂规硶瀹炵幇
  }
  ```
- **鍙橀噺鍚?*: 浣跨敤灏忛┘宄板懡鍚嶆硶
  ```dart
  final String appName = 'SysMaster-Pro';
  int counter = 0;
  ```
- **甯冨皵鍙橀噺**: 浠?is/has 寮€澶?  ```dart
  bool isRunning = false;
  bool hasPermission = true;
  ```
- **甯搁噺**: 浣跨敤鍏ㄥぇ鍐欏姞涓嬪垝绾垮垎闅?  ```dart
  const int MAX_RETRY_COUNT = 3;
  const String DEFAULT_THEME = 'light';
  ```

### 1.2 鏂囦欢鍛藉悕瑙勮寖
- **绫绘枃浠?*: 灏忛┘宄板懡鍚嶆硶锛屽 system_cleanup.dart
- **娴嬭瘯鏂囦欢**: 绫诲悕 + _test.dart锛屽 system_cleanup_test.dart
- **閰嶇疆鏂囦欢**: 灏忓啓瀛楁瘝鍔犱笅鍒掔嚎锛屽 app_config.yaml
- **璧勬簮鏂囦欢**: 灏忓啓瀛楁瘝鍔犱笅鍒掔嚎锛屽 error_icon.png

### 1.3 鐩綍缁撴瀯瑙勮寖
- **lib/models**: 鏁版嵁妯″瀷绫?- **lib/modules**: 鏍稿績鍔熻兘妯″潡
- **lib/services**: 鏈嶅姟绫伙紝澶勭悊涓氬姟閫昏緫
- **lib/utils**: 宸ュ叿绫诲拰鍑芥暟
- **lib/screens**: 椤甸潰缁勪欢
- **lib/widgets**: 閫氱敤缁勪欢
- **test**: 娴嬭瘯鏂囦欢
- **scripts**: 鑴氭湰鏂囦欢
- **reports**: 鎶ュ憡鏂囦欢
- **docs**: 鏂囨。鏂囦欢
- **build**: 鏋勫缓鑴氭湰
- **dist**: 鏋勫缓浜х墿

## 2. 浠ｇ爜璐ㄩ噺

### 2.1 閿欒澶勭悊
- 浣跨敤 try-catch 澶勭悊寮傚父
- 鑷畾涔夊紓甯哥被锛屾彁渚涜缁嗛敊璇俊鎭?- 璁板綍閿欒鏃ュ織
- 鍚戠敤鎴锋彁渚涘弸濂界殑閿欒鎻愮ず

**绀轰緥**:
```dart
Future&lt;void&gt; optimizeSystem() async {
  try {
    await _cleanupTempFiles();
    await _optimizeRegistry();
    await _defragmentDisk();
  } on FileSystemException catch (e) {
    _logger.error('鏂囦欢绯荤粺閿欒: ${e.message}', 'SystemOptimizer');
    throw CustomError(
      type: ErrorType.fileOperation,
      message: '娓呯悊涓存椂鏂囦欢澶辫触',
      details: e.message,
      originalError: e,
    );
  } catch (e) {
    _logger.error('绯荤粺浼樺寲澶辫触: $e', 'SystemOptimizer');
    throw CustomError(
      type: ErrorType.unknown,
      message: '绯荤粺浼樺寲澶辫触',
      details: '鏈煡閿欒',
      originalError: e,
    );
  }
}
```

### 2.2 娴嬭瘯瑙勮寖
- 涓烘墍鏈夋牳蹇冨姛鑳界紪鍐欏崟鍏冩祴璇?- 娴嬭瘯瑕嗙洊鐜囩洰鏍囷細鏍稿績妯″潡 &gt; 80%
- 浣跨敤 mockito 妯℃嫙渚濊禆
- 娴嬭瘯鏂囦欢涓庢簮鏂囦欢瀵瑰簲
- 娴嬭瘯鏂规硶鍛藉悕锛歵est + 娴嬭瘯鍐呭

**绀轰緥**:
```dart
void main() {
  group('SystemCleanup', () {
    test('cleanupTempFiles should return true on success', () async {
      // 鍑嗗娴嬭瘯鏁版嵁
      final systemCleanup = SystemCleanup();
      // 鎵ц娴嬭瘯
      final result = await systemCleanup.cleanupTempFiles();
      // 楠岃瘉缁撴灉
      expect(result, isTrue);
    });
  });
}
```

### 2.3 鎬ц兘浼樺寲
- 閬垮厤棰戠箒鐨?I/O 鎿嶄綔
- 浣跨敤缂撳瓨鍑忓皯閲嶅璁＄畻
- 浼樺寲鏁版嵁搴撴煡璇?- 浣跨敤寮傛缂栫▼澶勭悊鑰楁椂鎿嶄綔
- 閬垮厤鍐呭瓨娉勬紡

## 3. 鏋舵瀯璁捐

### 3.1 妯″潡鍖栬璁?- 姣忎釜鍔熻兘妯″潡鐙珛灏佽
- 妯″潡闂撮€氳繃鎺ュ彛閫氫俊
- 浣庤€﹀悎锛岄珮鍐呰仛
- 渚夸簬鎵╁睍鍜岀淮鎶?### 3.2 渚濊禆娉ㄥ叆
- 浣跨敤 Provider 杩涜鐘舵€佺鐞嗭紙鏈娇鐢?Riverpod锛?- 閬垮厤纭紪鐮佷緷璧?- 渚夸簬娴嬭瘯鍜屾浛鎹?### 3.3 鍒嗗眰鏋舵瀯
- **琛ㄧず灞?*: 椤甸潰鍜岀粍浠?- **涓氬姟閫昏緫灞?*: 鏈嶅姟绫?- **鏁版嵁璁块棶灞?*: 鏁版嵁妯″瀷鍜屽瓨鍌?- **鍩虹璁炬柦灞?*: 宸ュ叿绫诲拰澶栭儴渚濊禆

## 4. 鏂囨。瑙勮寖

### 4.1 浠ｇ爜鏂囨。
- 姣忎釜绫诲拰鏂规硶閮借鏈夋枃妗ｆ敞閲?- 鏂囨。娉ㄩ噴鍖呭惈鍔熻兘鎻忚堪銆佸弬鏁拌鏄庛€佽繑鍥炲€艰鏄?- 浣跨敤 Dartdoc 鏍煎紡

### 4.2 椤圭洰鏂囨。
- 浣跨敤 Markdown 鏍煎紡
- 淇濇寔鏂囨。涓庝唬鐮佷竴鑷?- 瀹氭湡鏇存柊鏂囨。
- 浣跨敤 OpenSpec 鐩綍缁撴瀯

### 4.3 CHANGELOG
- 璁板綍鎵€鏈夌増鏈彉鏇?- 浣跨敤璇箟鍖栫増鏈彿
- 鎸夌収鏍煎紡璁板綍姣忎釜鐗堟湰鐨勫彉鏇村唴瀹?**绀轰緥**:
```markdown
# CHANGELOG
## 1.0.10 (2025-12-14)
### 鏂板鍔熻兘
- 鏂板鍐呭瓨娓呯悊鍔熻兘
- 鏂板鍚姩椤圭鐞嗗姛鑳?### 淇闂
- 淇浜嗙郴缁熺洃鎺фā鍧楃殑鍐呭瓨娉勬紡闂
- 淇浜嗙鐩樼┖闂村垎鏋愭ā鍧楃殑璁＄畻閿欒
### 浼樺寲
- 浼樺寲浜嗘€ц兘鐩戞帶妯″潡鐨勫搷搴旈€熷害
- 浼樺寲浜嗙敤鎴风晫闈?```

## 5. 鐗堟湰鎺у埗

### 5.1 Git 瑙勮寖
- 鍒嗘敮鍛藉悕锛歠eature/鍔熻兘鍚嶃€乥ugfix/闂鎻忚堪
- 鎻愪氦淇℃伅锛氱畝娲佹槑浜嗭紝浣跨敤涓枃
- 姣忎釜鎻愪氦鍙寘鍚竴涓姛鑳芥垨淇
- 瀹氭湡鍚堝苟鍒颁富鍒嗘敮

### 5.2 鐗堟湰鍙疯鑼?- 浣跨敤璇箟鍖栫増鏈彿锛圫emVer锛夛細MAJOR.MINOR.PATCH
- MAJOR锛氫笉鍏煎鐨勭牬鍧忔€у彉鏇?- MINOR锛氬悜涓嬪吋瀹圭殑鏂板姛鑳?- PATCH锛氬悜涓嬪吋瀹圭殑闂淇

## 6. 鏋勫缓鍜屽彂甯冩祦绋?### 6.1 寮€鍙戞瀯寤?```bash
# 杩愯寮€鍙戠増鏈?flutter run -d windows

# 鏋勫缓寮€鍙戠増鏈?flutter build windows --debug
```

### 6.2 鍙戝竷鏋勫缓
```bash
# 鏋勫缓鍙戝竷鐗堟湰
flutter build windows --release

# 鏋勫缓閰嶇疆鏂囦欢鐗堟湰锛堢敤浜庢€ц兘鍒嗘瀽锛?flutter build windows --profile
```

### 6.3 鍙戝竷姝ラ
1. 鏇存柊鐗堟湰鍙凤細淇敼 `pubspec.yaml` 涓殑 version 瀛楁
2. 鏇存柊 CHANGELOG.md锛氳褰曠増鏈彉鏇村唴瀹?3. 鏋勫缓鍙戝竷鐗堟湰锛歚flutter build windows --release`
4. 鎵撳寘瀹夎绋嬪簭锛氫娇鐢?Inno Setup 鎴栧叾浠栨墦鍖呭伐鍏?5. 鍙戝竷鍒?GitHub Releases

## 7. 瀹夊叏瑙勮寖

- 閬垮厤纭紪鐮佹晱鎰熶俊鎭?- 浣跨敤瀹夊叏鐨?API 璋冪敤
- 楠岃瘉鐢ㄦ埛杈撳叆
- 鍔犲瘑瀛樺偍鏁忔劅鏁版嵁
- 瀹氭湡鏇存柊渚濊禆

## 8. 鎸佺画闆嗘垚/鎸佺画閮ㄧ讲

- 閰嶇疆 CI/CD 娴佺▼
- 鑷姩杩愯娴嬭瘯
- 鑷姩鏋勫缓鍜岄儴缃?- 鐢熸垚鏋勫缓鎶ュ憡

## 9. 鍥㈤槦鍗忎綔

- 閬靛惊浠ｇ爜瀹℃煡娴佺▼
- 浣跨敤缁熶竴鐨勫紑鍙戝伐鍏峰拰閰嶇疆
- 瀹氭湡鍙紑鍥㈤槦浼氳
- 鍏变韩鐭ヨ瘑鍜岀粡楠?## 10. 浠ｇ爜瀹℃煡

- 妫€鏌ヤ唬鐮佹牸寮忓拰鍛藉悕
- 妫€鏌ラ敊璇鐞?- 妫€鏌ユ€ц兘浼樺寲
- 妫€鏌ュ畨鍏ㄦ€?- 妫€鏌ユ祴璇曡鐩栫巼
## 11. 缁存姢瑙勮寖

- 瀹氭湡鏇存柊渚濊禆
- 淇宸茬煡闂
- 浼樺寲鎬ц兘
- 鏀硅繘鐢ㄦ埛浣撻獙
- 鏂囨。鏇存柊

## 12. 闄勫垯

- 鏈鑼冮€傜敤浜?SysMaster-Pro 椤圭洰鐨勬墍鏈夊紑鍙戜汉鍛?- 鏈鑼冧細鏍规嵁椤圭洰杩涘睍瀹氭湡鏇存柊
- 濡傛湁鐤戦棶锛岃鍜ㄨ椤圭洰璐熻矗浜?**鏈€鍚庢洿鏂版椂闂?*: 2026-01-07 16:33
**鐗堟湰**: 1.1.0
