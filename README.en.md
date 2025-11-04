<div align="center">
  <h1>SysMaster Pro</h1>
  <p>Powerful System Management & Optimization Tool</p>
</div>

[中文](README.md) | [English](README.en.md)

## Introduction

SysMaster Pro is a comprehensive cross-platform system utility primarily focused on Windows system optimization, developed using Dart/Flutter. It helps users monitor, manage, and optimize system performance with a modern UI experience. Supports both Windows desktop application and Web application.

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
- Modern web browser (Web version)
- Administrator privileges (required for certain system operations)

### Development Environment
- Flutter 3.0 or higher
- Dart 3.0 or higher
- Visual Studio 2022 (Windows build)
- Chrome/Edge (Web development)

## Installation

### Development Setup
1. Ensure Flutter SDK 3.0 or higher is installed on your system
2. Clone the repository: `git clone https://github.com/SutChan/SysMaster-Pro.git`
3. Navigate to the project directory: `cd SysMaster-Pro`
4. Install dependencies: `flutter pub get`
5. Run the application:
   - Windows version: `flutter run -d windows`
   - Web version: `flutter run -d chrome`

### Binary Installation

You can find the pre-built executable in the `dist` directory after building the project:

### Build Release Version
1. Build Windows version: `flutter build windows --release`
2. Build Web version: `flutter build web`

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
- **UI**: Modern interface built with Flutter widgets supporting both desktop and web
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
├── .gitattributes
├── .gitignore
├── .metadata
├── App.config
├── LICENSE
├── README.en.md
├── README.md              (This file)
├── analysis_options.yaml
├── assets/                (Static resource files)
├── build/                 (Build output directory)
├── dist/                  (Distribution directory)
├── docs/                  (Project documentation)
├── lib/                   (Dart/Flutter project code)
│   ├── main.dart          (Application entry)
│   ├── models/            (Data models)
│   ├── modules/           (Functional modules)
│   ├── pages/             (Page components)
│   ├── providers/         (State management)
│   ├── screens/           (UI screens)
│   ├── services/          (Service components)
│   ├── utils/             (Utility classes)
│   └── widgets/           (UI components)
├── pubspec.yaml           (Flutter dependencies)
├── run_as_admin.bat       (Run as administrator script)
├── src/                   (Other source code)
└── test/                  (Test files)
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
  <p>© 2025 SutChan. All rights reserved.</p>
</div>