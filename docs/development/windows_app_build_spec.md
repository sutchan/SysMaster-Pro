# Windows 搴旂敤鏋勫缓瑙勮寖

**鏂囦欢鐗堟湰**: 1.6.6
**鏇存柊鏃ユ湡**: 2026-08-19
**浣滆€?*: Sut
**瀵瑰簲搴旂敤鐗堟湰**: 1.6.6

## 1. 鏋勫缓鐜鍑嗗

### 1.1 绯荤粺瑕佹眰

- **鎿嶄綔绯荤粺**: Windows 10/11锛?4 浣嶏級
- **.NET Framework**: 4.8 鎴栨洿楂樼増鏈?- **鍐呭瓨**: 鑷冲皯 8GB RAM
- **纾佺洏绌洪棿**: 鑷冲皯 20GB 鍙敤绌洪棿
- **CPU**: 鑷冲皯 4 鏍稿鐞嗗櫒

### 1.2 寮€鍙戝伐鍏?
- **Visual Studio**: 2022 鎴栨洿楂樼増鏈紝瀹夎"浣跨敤 C++ 鐨勬闈㈠紑鍙?宸ヤ綔璐熻浇
- **Flutter SDK**: 3.0+ 绋冲畾鐗?- **Git**: 2.30+ 鐗堟湰
- **CMake**: 3.19+ 鐗堟湰
- **Ninja**: 1.10+ 鐗堟湰

### 1.3 鐜鍙橀噺閰嶇疆

- **FLUTTER_HOME**: Flutter SDK 瀹夎鐩綍
- **PATH**: 鍖呭惈 Flutter bin 鐩綍銆丟it bin 鐩綍銆丆Make bin 鐩綍
- **VSCODE_HOME**: Visual Studio Code 瀹夎鐩綍锛堝彲閫夛級

## 2. Flutter Windows 鏋勫缓閰嶇疆

### 2.1 椤圭洰閰嶇疆

#### 2.1.1 pubspec.yaml 閰嶇疆

```yaml
name: sysmaster_pro
description: Windows绯荤粺涓撲笟鎬ц兘浼樺寲宸ュ叿
version: 1.5.0

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  provider: ^6.1.0
  intl: ^0.20.2
  shared_preferences: ^2.2.2
  fl_chart: ^0.69.0
  process_run: ^1.2.4
  system_info2: ^4.0.0
  path_provider: ^2.1.0
  file: ^7.0.0
  window_manager: ^0.4.2
  logging: ^1.1.1
  url_launcher: ^6.2.0
  dio: ^5.4.0
  sqlite3: ^2.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/icons/
    - assets/images/
```

#### 2.1.2 Windows 鐗瑰畾閰嶇疆

**windows/runner/CMakeLists.txt**:

```cmake
cmake_minimum_required(VERSION 3.14)

project(runner LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Flutter REQUIRED)
if (NOT Flutter_FOUND)
  message(FATAL_ERROR "Could not find Flutter")
endif()

add_executable(runner
  runner.cpp
  flutter_window.cpp
  main.cpp
)

flutter_install_application(runner)

set_target_properties(runner PROPERTIES
  WIN32_EXECUTABLE ON
  MACOSX_BUNDLE FALSE
)

target_link_libraries(runner PRIVATE flutter)
target_link_libraries(runner PRIVATE FlutterEmbedder)
```

**windows/runner/runner.cpp**:

```cpp
#include "runner.h"

#include <flutter_windows.h>
#include <shobjidl.h>

#include "flutter_window.h"

bool RunLoop::Run() {
  MSG msg;
  while (GetMessage(&msg, nullptr, 0, 0)) {
    TranslateMessage(&msg);
    DispatchMessage(&msg);
  }
  return msg.wParam == FALSE;
}
```

### 2.2 鏋勫缓绫诲瀷

| 鏋勫缓绫诲瀷     | 鍛戒护                              | 鐢ㄩ€?       | 杈撳嚭鐩綍                |
| ------------ | --------------------------------- | ---------- | ----------------------- |
| 璋冭瘯鏋勫缓     | `flutter build windows --debug`   | 寮€鍙戝拰璋冭瘯 | `build\windows\debug`   |
| 閰嶇疆鏂囦欢鏋勫缓 | `flutter build windows --profile` | 鎬ц兘鍒嗘瀽   | `build\windows\profile` |
| 鍙戝竷鏋勫缓     | `flutter build windows --release` | 鏈€缁堝彂甯?  | `build\windows\release` |

## 3. 鏋勫缓娴佺▼

### 3.1 寮€鍙戞瀯寤烘祦绋?
1. **鍏嬮殕浠ｇ爜浠撳簱**

   ```bash
   git clone https://github.com/sutchan/SysMaster-Pro.git
   cd SysMaster-Pro
   ```

2. **瀹夎渚濊禆**

   ```bash
   flutter pub get
   ```

3. **杩愯寮€鍙戠増鏈?*

   ```bash
   flutter run -d windows
   ```

4. **鏋勫缓璋冭瘯鐗堟湰**

   ```bash
   flutter build windows --debug
   ```

### 3.2 鍙戝竷鏋勫缓娴佺▼

1. **鏇存柊鐗堟湰鍙?*

   - 淇敼 `pubspec.yaml` 涓殑 version 瀛楁
   - 鏇存柊 `windows/runner/resources/app.manifest` 涓殑鐗堟湰淇℃伅

2. **杩愯娴嬭瘯**

   ```bash
   flutter test
   ```

3. **浠ｇ爜鍒嗘瀽**

   ```bash
   flutter analyze
   ```

4. **鏋勫缓鍙戝竷鐗堟湰**

   ```bash
   flutter build windows --release
   ```

5. **楠岃瘉鏋勫缓缁撴灉**

   - 妫€鏌?`build\windows\release` 鐩綍鏄惁鐢熸垚浜嗗彲鎵ц鏂囦欢
   - 杩愯搴旂敤绋嬪簭锛岀‘淇濆姛鑳芥甯?
## 4. 搴旂敤鎵撳寘

### 4.1 鐩綍缁撴瀯

```
SysMaster-Pro/
鈹溾攢鈹€ build/
鈹?  鈹斺攢鈹€ windows/
鈹?      鈹斺攢鈹€ release/
鈹?          鈹溾攢鈹€ runner.exe          # 涓诲彲鎵ц鏂囦欢
鈹?          鈹溾攢鈹€ flutter_windows.dll  # Flutter 杩愯鏃?鈹?          鈹斺攢鈹€ data/              # 璧勬簮鏂囦欢
鈹溾攢鈹€ assets/                         # 闈欐€佽祫婧?鈹溾攢鈹€ lib/                           # 婧愪唬鐮?鈹斺攢鈹€ windows/                       # Windows 鐗瑰畾浠ｇ爜
```

### 4.2 瀹夎绋嬪簭鎵撳寘

#### 4.2.1 浣跨敤 Inno Setup

**瀹夎 Inno Setup**:

1. 浠?[Inno Setup 瀹樼綉](https://jrsoftware.org/isinfo.php) 涓嬭浇骞跺畨瑁呮渶鏂扮増鏈?2. 瀹夎 Inno Setup Unicode 鐗堟湰

**鍒涘缓瀹夎鑴氭湰** (`installer.iss`):

```iss
[Setup]
AppName=SysMaster-Pro
AppVersion=1.0.13
AppPublisher=Sut
AppPublisherURL=https://github.com/sutchan
AppSupportURL=https://github.com/sutchan/SysMaster-Pro/issues
AppUpdatesURL=https://github.com/sutchan/SysMaster-Pro
DefaultDirName={pf}\SysMaster-Pro
DefaultGroupName=SysMaster-Pro
OutputBaseFilename=sysmaster-pro-setup
Compression=lzma2/ultra64
SolidCompression=yes

[Files]
Source: "build\windows\release\runner.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\release\flutter_windows.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\release\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\SysMaster-Pro"; Filename: "{app}\runner.exe"
Name: "{commondesktop}\SysMaster-Pro"; Filename: "{app}\runner.exe"

[Run]
Filename: "{app}\runner.exe"; Description: "杩愯 SysMaster-Pro"; Flags: nowait postinstall skipifsilent
```

**鏋勫缓瀹夎绋嬪簭**:

1. 鎵撳紑 Inno Setup Compiler
2. 鍔犺浇 `installer.iss` 鑴氭湰
3. 鐐瑰嚮 "Compile" 鎸夐挳
4. 瀹夎绋嬪簭灏嗙敓鎴愬湪鑴氭湰鎵€鍦ㄧ洰褰?
#### 4.2.2 浣跨敤 WiX Toolset

**瀹夎 WiX Toolset**:

1. 浠?[WiX Toolset 瀹樼綉](https://wixtoolset.org/) 涓嬭浇骞跺畨瑁呮渶鏂扮増鏈?2. 瀹夎 WiX Visual Studio 鎵╁睍锛堝彲閫夛級

**鍒涘缓 WiX 椤圭洰**:

1. 鍒涘缓 `Product.wxs` 鏂囦欢
2. 閰嶇疆浜у搧淇℃伅鍜屾枃浠跺寘鍚?3. 鏋勫缓 MSI 瀹夎鍖?
## 5. 绛惧悕鍜屽彂甯?
### 5.1 浠ｇ爜绛惧悕

#### 5.1.1 鍑嗗鏁板瓧璇佷功

- 浠庡彲淇＄殑璇佷功棰佸彂鏈烘瀯 (CA) 鑾峰彇浠ｇ爜绛惧悕璇佷功
- 鎴栦娇鐢ㄨ嚜绛惧悕璇佷功锛堜粎鐢ㄤ簬娴嬭瘯锛?
#### 5.1.2 绛惧悕鍙墽琛屾枃浠?
```powershell
# 浣跨敤 signtool.exe 绛惧悕
& "C:\Program Files (x86)\Windows Kits\10\bin\10.0.19041.0\x64\signtool.exe" sign /f "certificate.pfx" /p "password" /t "http://timestamp.digicert.com" "build\windows\release\runner.exe"
```

### 5.2 鍙戝竷娴佺▼

1. **鍒涘缓鍙戝竷鍒嗘敮**

   ```bash
   git checkout -b release/1.0.13
   ```

2. **鎻愪氦鍙戝竷鏇存敼**

   ```bash
   git add .
   git commit -m "chore: 鍙戝竷鐗堟湰 1.0.13"
   git push origin release/1.0.13
   ```

3. **鍒涘缓 GitHub Release**

   - 鐧诲綍 GitHub
   - 瀵艰埅鍒颁粨搴?   - 鐐瑰嚮 "Releases" 鈫?"Draft a new release"
   - 濉啓鐗堟湰淇℃伅鍜屽彂甯冭鏄?   - 涓婁紶鏋勫缓浜х墿

4. **鍙戝竷鍒板簲鐢ㄥ晢搴?* (鍙€?

   - 鍑嗗 Windows 搴旂敤鍟嗗簵鎻愪氦鏉愭枡
   - 閬靛惊 Microsoft Store 鍙戝竷鎸囧崡

## 6. 鏁呴殰鎺掓煡

### 6.1 甯歌鏋勫缓閿欒

#### 6.1.1 Visual Studio 鐩稿叧閿欒

- **閿欒**: 鎵句笉鍒?Visual Studio
  **瑙ｅ喅鏂规**: 瀹夎 Visual Studio 2022 骞剁‘淇濆畨瑁呬簡"浣跨敤 C++ 鐨勬闈㈠紑鍙?宸ヤ綔璐熻浇

- **閿欒**: 鎵句笉鍒?Windows SDK
  **瑙ｅ喅鏂规**: 瀹夎鏈€鏂扮殑 Windows SDK 鎴栧湪 Visual Studio 瀹夎绋嬪簭涓坊鍔?Windows SDK

#### 6.1.2 Flutter 鐩稿叧閿欒

- **閿欒**: Flutter 鐗堟湰涓嶅吋瀹?  **瑙ｅ喅鏂规**: 浣跨敤 Flutter 3.0+ 绋冲畾鐗?- **閿欒**: 渚濊禆椤瑰啿绐?  **瑙ｅ喅鏂规**: 杩愯 `flutter pub upgrade` 鏇存柊渚濊禆

#### 6.1.3 鏋勫缓宸ュ叿閿欒

- **閿欒**: CMake 鐗堟湰杩囦綆
  **瑙ｅ喅鏂规**: 瀹夎 CMake 3.19+ 鐗堟湰

- **閿欒**: Ninja 鏈壘鍒?  **瑙ｅ喅鏂规**: 瀹夎 Ninja 骞舵坊鍔犲埌 PATH

### 6.2 璋冭瘯鎶€宸?
- **鏌ョ湅璇︾粏鏋勫缓鏃ュ織**:

  ```bash
  flutter build windows --release -v
  ```

- **妫€鏌?Flutter 鐜**:

  ```bash
  flutter doctor -v
  ```

- **娓呯悊鏋勫缓缂撳瓨**:

  ```bash
  flutter clean
  flutter pub get
  ```

## 7. 鎬ц兘浼樺寲

### 7.1 鏋勫缓浼樺寲

- **浣跨敤棰勭紪璇戜簩杩涘埗鏂囦欢**
- **鍚敤澧為噺鏋勫缓**
- **浼樺寲渚濊禆椤?*
- **鍑忓皯璧勬簮鏂囦欢澶у皬**

### 7.2 杩愯鏃朵紭鍖?
- **浣跨敤 AOT 缂栬瘧**
- **浼樺寲鍚姩鏃堕棿**
- **鍑忓皯鍐呭瓨浣跨敤**
- **浼樺寲 UI 娓叉煋鎬ц兘**

## 8. 鑷姩鍖栨瀯寤?
### 8.1 CI/CD 閰嶇疆

#### 8.1.1 GitHub Actions

**鍒涘缓 `.github/workflows/build.yml`**:

```yaml
name: Windows Build

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  build:
    runs-on: windows-latest

    steps:
      - uses: actions/checkout@v3

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: "3.3.0"

      - name: Install dependencies
        run: flutter pub get

      - name: Run tests
        run: flutter test

      - name: Build release
        run: flutter build windows --release

      - name: Upload build artifact
        uses: actions/upload-artifact@v3
        with:
          name: windows-build
          path: build/windows/release
```

#### 8.1.2 Azure DevOps

**鍒涘缓绠￠亾閰嶇疆**:

- 閫夋嫨 "Windows" 浣滀负浠ｇ悊姹?- 娣诲姞 Flutter 宸ュ叿瀹夎姝ラ
- 閰嶇疆鏋勫缓鍜屾祴璇曟楠?- 璁剧疆 artifact 鍙戝竷

### 8.2 鑷姩鍖栨祴璇?
- **鍗曞厓娴嬭瘯**:

  ```bash
  flutter test
  ```

- **闆嗘垚娴嬭瘯**:

  ```bash
  flutter test integration_test
  ```

- **浠ｇ爜瑕嗙洊鐜?*:

  ```bash
  flutter test --coverage
  ```

## 9. 鐗堟湰绠＄悊

### 9.1 鐗堟湰鍙疯鑼?
浣跨敤璇箟鍖栫増鏈彿 (SemVer): MAJOR.MINOR.PATCH

- **MAJOR**: 涓嶅吋瀹圭殑鐮村潖鎬у彉鏇?- **MINOR**: 鍚戜笅鍏煎鐨勬柊鍔熻兘
- **PATCH**: 鍚戜笅鍏煎鐨勯棶棰樹慨澶?
### 9.2 鍙戝竷鍒嗘敮绠＄悊

- **main**: 绋冲畾鐗堟湰
- **develop**: 寮€鍙戠増鏈?- **release/x.y.z**: 鍙戝竷鍑嗗
- **hotfix/x.y.z**: 绱ф€ヤ慨澶?
### 9.3 鍙樻洿鏃ュ織

**CHANGELOG.md**:

```markdown
# CHANGELOG

## 1.0.13 (2026-01-07)

### 鏂板鍔熻兘

- 鏂板鍐呭瓨娓呯悊鍔熻兘
- 鏂板鍚姩椤圭鐞嗗姛鑳?
### 淇闂

- 淇浜嗙郴缁熺洃鎺фā鍧楃殑鍐呭瓨娉勬紡闂
- 淇浜嗙鐩樺垎鏋愭ā鍧楃殑璁＄畻閿欒

### 浼樺寲

- 浼樺寲浜嗘€ц兘鐩戞帶妯″潡鐨勫搷搴旈€熷害
- 浼樺寲浜嗙敤鎴风晫闈?```

## 10. 鏈€浣冲疄璺?
### 10.1 浠ｇ爜瑙勮寖

- **閬靛惊 Flutter 椋庢牸鎸囧崡**
- **浣跨敤 null 瀹夊叏**
- **娣诲姞閫傚綋鐨勬敞閲?*
- **淇濇寔浠ｇ爜绠€娲?*

### 10.2 鏋勫缓瑙勮寖

- **浣跨敤绋冲畾鐨?Flutter 鐗堟湰**
- **閿佸畾渚濊禆鐗堟湰**
- **瀹氭湡鏇存柊渚濊禆**
- **娴嬭瘯鎵€鏈夋瀯寤虹被鍨?*

### 10.3 鍙戝竷瑙勮寖

- **閬靛惊璇箟鍖栫増鏈?*
- **鎻愪緵璇︾粏鐨勫彂甯冭鏄?*
- **绛惧悕鎵€鏈夊彂甯冩瀯寤?*
- **淇濇寔鍙戝竷鍘嗗彶瀹屾暣**

## 11. 闄勫綍

### 11.1 鏈夌敤鐨勫伐鍏?
- **Visual Studio Code**: 鎺ㄨ崘鐨勪唬鐮佺紪杈戝櫒
- **Flutter DevTools**: 鎬ц兘鍒嗘瀽鍜岃皟璇曞伐鍏?- **Process Explorer**: Windows 杩涚▼鍒嗘瀽宸ュ叿
- **Dependency Walker**: DLL 渚濊禆鍒嗘瀽宸ュ叿

### 11.2 鍙傝€冩枃妗?
- [Flutter Windows 鏂囨。](https://docs.flutter.dev/desktop/windows)
- [Visual Studio 鏂囨。](https://docs.microsoft.com/en-us/visualstudio/)
- [Inno Setup 鏂囨。](https://jrsoftware.org/ishelp/)
- [GitHub Actions 鏂囨。](https://docs.github.com/en/actions)

### 11.3 鑱旂郴淇℃伅

- **椤圭洰涓婚〉**: https://github.com/sutchan/SysMaster-Pro
- **闂璺熻釜**: https://github.com/sutchan/SysMaster-Pro/issues
- **閭**: dev@sysmaster-pro.com

**鏈€鍚庢洿鏂版椂闂?*: 2026-01-07 16:33
**鐗堟湰**: 1.1.0
