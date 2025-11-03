<div align="center">
  <h1>SysMaster Pro</h1>
  <p>Powerful Windows System Management & Optimization Tool</p>
</div>

[中文](README.md) | [English](README.en.md)

## Introduction

SysMaster Pro is a comprehensive Windows system utility built with Dart/Flutter, designed to help users monitor, manage, and optimize their Windows system performance. With a modern interface and powerful features, it provides essential tools for both casual users and IT professionals to keep their Windows systems running at peak performance.

## Key Features

- **Process Management**: View, monitor, and control running processes with detailed information about CPU and memory usage.
- **Performance Monitoring**: Real-time monitoring of CPU, memory, disk, and network usage with support for exporting performance reports in CSV, JSON, and PDF formats, and historical data tracking.
- **Memory Optimization**: Clean and optimize system memory to improve performance.
- **System Information Collection**: Collect and display comprehensive system information, including hardware, software, network, and operating system details.
- **System Log Viewing**: Access and analyze application logs for troubleshooting.

## System Requirements

- Windows 10/11
- Flutter 3.0 or later (for development)
- Administrator privileges (required for certain operations)

## Installation

### Development Setup
1. Ensure Flutter SDK is installed on your system
2. Clone the repository: `git clone https://github.com/SutChan/SysMaster-Pro.git`
3. Navigate to the project directory: `cd SysMaster-Pro`
4. Install dependencies: `flutter pub get`
5. Run the application: `flutter run -d windows`

### Binary Installation

You can find the pre-built executable in the `dist` directory after building the project:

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
- **UI**: Modern Windows interface built with Flutter widgets
- **Modules**: Collection of functional modules, including:
  - ProcessManager: Process management functionality
  - PerformanceMonitor: Real-time performance monitoring
  - MemoryCleaner: Memory optimization functionality
  - SystemOptimizer: Windows system optimization tools
  - LogManager: Application logging and monitoring
- **Utils**: Utility classes providing common functionality support
- **Services**: Windows-specific services and utilities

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
├── lib/                   # Dart/Flutter source code
│   ├── main.dart          # Application entry point
│   ├── models/            # Data models
│   ├── modules/           # Feature modules
│   ├── screens/           # UI screens
│   ├── services/          # Windows-specific services
│   └── utils/             # Utility classes
├── build/                 # Build output directory
├── dist/                  # Distribution directory
├── docs/                  # Project documentation
├── pubspec.yaml           # Flutter dependencies
└── build scripts/         # Various build and debug scripts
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