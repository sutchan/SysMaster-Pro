<div align="center">
  <h1>SysMaster Pro</h1>
  <p>Powerful System Management & Optimization Tool</p>
</div>

[涓枃](README.md) | [English](README.en.md)

## Introduction

SysMaster Pro is a comprehensive Windows-exclusive system utility specifically designed for Windows system optimization, developed using Dart/Flutter. It helps users monitor, manage, and optimize Windows system performance with a modern UI experience.

## Key Features

- **Process Management**: View, terminate, and adjust process priorities with detailed CPU and memory usage monitoring.
- **Performance Monitoring**: Real-time monitoring of CPU, memory, disk, and network usage with support for exporting performance reports in CSV, JSON, and PDF formats, and historical data tracking.
- **System Information Collection**: Obtain detailed hardware and software information about the system, including CPU, motherboard, memory, hard drives, etc.
- **Memory Optimization**: Clean and optimize system memory usage with one-click resource release.
- **System Optimization**: Optimize startup items, system services, and network settings to enhance overall system performance.
- **System Log Viewing**: View application log records for troubleshooting purposes.
- **Settings Management**: Configure application behavior and preferences.
- **Maintenance Center**: An integrated one-stop maintenance platform that combines memory cleaning, system optimization, and performance monitoring.
- **Disk Management**: Monitor disk usage and performance.
- **Network Monitoring**: Detailed monitoring of network activity, including upload/download speeds.

## System Requirements

### Runtime Environment

- Windows 10/11 (Desktop version)
- Administrator privileges (required for certain system operations)

### Development Environment

- Flutter 3.0 or higher
- Dart 3.0 or higher
- Visual Studio 2022 (Windows build)

## Installation

### Development Setup
1. Ensure Flutter SDK 3.0 or higher is installed on your system
2. Clone the repository: `git clone https://github.com/SutChan/SysMaster-Pro.git`
3. Navigate to the project directory: `cd SysMaster-Pro`
4. Install dependencies: `flutter pub get`
5. Run the application:
   - Windows version: `flutter run -d windows`

### Binary Installation

You can find the pre-built executable in the `dist` directory after building the project:

### Build Release Version
1. Build Windows version: `flutter build windows --release`

### Windows Build Requirements

Windows version build requires:

- Visual Studio 2022 Community or higher
- Desktop development with C++ workload
- Windows SDK components

## Usage

### Process Management

- View all running processes with detailed information, including CPU usage, memory footprint, thread count, etc.
- Sort processes by CPU usage, memory usage, or name to quickly identify resource-intensive programs
- Terminate unresponsive processes to free up system resources
- Adjust process priorities to optimize system resource allocation

### Performance Monitoring

- Monitor real-time CPU and memory usage with intuitive charts
- Track disk read/write rates to monitor storage performance
- Monitor network activity, including upload/download speeds
- View historical performance data to analyze system performance trends

### Memory Optimization

- View memory usage statistics to understand system memory status
- Clean system memory with one click to free up occupied memory resources
- Monitor memory usage by process to identify memory hogs

### System Information Collection

- Get comprehensive system information, including OS, hardware, software, and network details
- Display hardware details such as CPU, motherboard, memory, hard drives, etc.
- View installed software list
- Show network adapters and connection information

## Technical Architecture

SysMaster Pro adopts a modular design built with Flutter, consisting of the following main components:

- **Core**: Core functionality module responsible for initializing and coordinating various sub-modules
- **UI**: Modern interface built with Flutter widgets optimized for Windows desktop
- **Modules**: Collection of functional modules, including:
  - ProcessManager: Process management functionality
  - PerformanceMonitor: Real-time performance monitoring
  - MemoryCleaner: Memory optimization functionality
  - SystemOptimizer: System optimization tools
  - LogManager: Application logging and monitoring
- **Utils**: Utility classes providing common functionality support
- **Services**: Platform-specific services and utilities

## Technical Stack

- **Development Language**: Dart
- **UI Framework**: Flutter 3.35.5
- **State Management**: Provider, Flutter Riverpod
- **Configuration Storage**: JSON, SharedPreferences
- **Window Management**: window_manager
- **Chart Display**: fl_chart
- **File Operations**: file, path, path_provider
- **System Interaction**: process_run, system_info2
- **Network Requests**: http

## Contributing

We welcome contributions from the community! If you'd like to contribute to the project, please follow these steps:

1. Fork this repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Project Structure

```
SysMaster-Pro/
鈹溾攢鈹€ .gitattributes
鈹溾攢鈹€ .gitignore
鈹溾攢鈹€ .metadata
鈹溾攢鈹€ App.config
鈹溾攢鈹€ LICENSE
鈹溾攢鈹€ README.en.md
鈹溾攢鈹€ README.md              (This file)
鈹溾攢鈹€ analysis_options.yaml
鈹溾攢鈹€ assets/                (Static resource files)
鈹溾攢鈹€ build/                 (Build output directory)
鈹溾攢鈹€ dist/                  (Distribution directory)
鈹溾攢鈹€ docs/                  (Project documentation)
鈹?  鈹溾攢鈹€ 01_椤圭洰姒傝堪/        (Project overview docs)
鈹?  鈹溾攢鈹€ 02_绯荤粺鏋舵瀯/        (System architecture docs)
鈹?  鈹溾攢鈹€ 03_鍔熻兘妯″潡/        (Functional module docs)
鈹?  鈹溾攢鈹€ 04_寮€鍙戞寚鍗?        (Development guides)
鈹?  鈹溾攢鈹€ 05_API鏂囨。/         (API documentation)
鈹?  鈹溾攢鈹€ 06_娴嬭瘯鏂囨。/        (Testing documentation)
鈹?  鈹溾攢鈹€ 07_鐢ㄦ埛鎵嬪唽/        (User manuals)
鈹?  鈹溾攢鈹€ 08_閮ㄧ讲鏂囨。/        (Deployment documentation)
鈹?  鈹溾攢鈹€ 09_鏁呴殰鎺掗櫎/        (Troubleshooting docs)
鈹?  鈹溾攢鈹€ 10_鐗堟湰鍘嗗彶/        (Version history)
鈹?  鈹溾攢鈹€ 11_椤圭洰绠＄悊/        (Project management)
鈹?  鈹溾攢鈹€ modules/           (Module detailed docs)
鈹?  鈹斺攢鈹€ 褰掓。/              (Archive)
鈹溾攢鈹€ lib/                   (Dart/Flutter project code)
鈹?  鈹溾攢鈹€ main.dart          (Application entry)
鈹?  鈹溾攢鈹€ models/            (Data models)
鈹?  鈹溾攢鈹€ modules/           (Functional modules)
鈹?  鈹溾攢鈹€ pages/             (Page components)
鈹?  鈹溾攢鈹€ providers/         (State management)
鈹?  鈹溾攢鈹€ screens/           (UI screens)
鈹?  鈹溾攢鈹€ services/          (Service components)
鈹?  鈹溾攢鈹€ utils/             (Utility classes)
鈹?  鈹斺攢鈹€ widgets/           (UI components)
鈹溾攢鈹€ pubspec.yaml           (Flutter dependencies)
鈹溾攢鈹€ run_as_admin.bat       (Run as administrator script)
鈹溾攢鈹€ src/                   (Other source code)
鈹斺攢鈹€ test/                  (Test files)
```

## License

This project is licensed under the GNU General Public License Version 2 (GPL v2) - see the [LICENSE](LICENSE) file for details.

## Contact

If you have any questions, suggestions, or feedback, please contact us through:

- GitHub Issues: [https://github.com/SutChan/SysMaster-Pro/issues](https://github.com/SutChan/SysMaster-Pro/issues)

## Acknowledgments

Thank you to all the developers and users who have contributed to this project!

---

<div align="center">
  <p>漏 2025 SutChan. All rights reserved.</p>
</div>\n\n

