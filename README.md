# SysMaster-Pro

**Last Updated**: 2026-05-05
**Version**: v1.4.0
**Status**: In Development
**License**: MIT

## Project Overview

SysMaster-Pro is a professional Windows system performance and optimization tool built with Flutter. It provides comprehensive system monitoring, memory cleanup, disk management, process management, network monitoring, and system optimization features with a modern Material Design 3 UI.

## Key Features

### Performance Monitoring
- **Real-time Performance Monitoring**: CPU, memory, disk, and network resource monitoring with configurable update intervals
- **Performance History**: System resource usage trend visualization with multiple chart types (line charts, heatmaps)
- **Performance Alerts**: Configurable performance threshold alerts with sound and notification support
- **Performance Reports**: Generate system performance analysis reports with export to multiple formats

### System Cleanup
- **Smart Memory Cleanup**: One-click system memory release, optimize system responsiveness with auto cleanup support
- **Deep Disk Cleanup**: Clean temporary files, cache files, log files, and junk files with customizable cleanup rules
- **Startup Manager**: Manage system startup items, disable unwanted autostart programs to optimize boot speed
- **Process Manager**: View and manage system processes with ability to end processes and view process details

### System Optimization
- **System Service Optimization**: Optimize system service configurations, disable unnecessary services to improve performance
- **Network Optimization**: Network adapter and performance optimization with support for multiple network environments
- **Disk Space Analysis**: Visualize disk space usage, quickly locate large files and folders
- **System Information**: Detailed system configuration and hardware information with export support

### Maintenance Features
- **Scheduled Tasks**: Configurable system maintenance scheduled tasks with multiple trigger conditions
- **Maintenance Records**: Maintenance operation result records with history viewing support
- **Log Management**: System log viewing and management with log filtering and search

## Technical Stack

| Category | Technology | Version |
|----------|------------|---------|
| **Framework** | Flutter | 3.x |
| **Language** | Dart | 3.x |
| **Target Platform** | Windows | 10/11 |
| **State Management** | Provider | 6.x |
| **UI Design** | Material Design 3 | - |
| **Charts** | fl_chart | 1.1.x |
| **Data Storage** | shared_preferences | 2.x |
| **Process Management** | process_run | 1.2.x |
| **Window Management** | window_manager | 0.4.x |

## Project Structure

```
├─ assets/           # Asset directory
│  ├─ fonts/        # Font resources
│  ├─ icons/         # Icon resources (SVG/PNG)
│  └─ images/        # Image resources
├─ data/             # Data storage directory
├─ docs/             # Project documentation
│  ├─ architecture/   # Architecture documents
│  ├─ features/       # Feature module documents
│  ├─ development/   # Development guides
│  ├─ testing/       # Testing documents
│  ├─ user-guide/    # User guides
│  └─ operations/     # Operations documents
├─ lib/               # Main source code
│  ├─ main.dart      # Application entry point
│  ├─ l10n/          # Internationalization
│  ├─ models/        # Data models
│  │  └─ process/    # Process-related models
│  ├─ modules/       # Core function modules
│  ├─ providers/     # State management (Provider)
│  ├─ screens/       # Page components
│  ├─ services/      # Service layer (business logic)
│  │  ├─ file/       # File operation services
│  │  ├─ system/     # System services
│  │  ├─ network/    # Network services
│  │  └─ storage/    # Storage services
│  ├─ utils/         # Utility classes and helpers
│  └─ widgets/       # Common UI components
├─ openspec/         # Project specification documents
├─ scripts/          # Script files
├─ test/             # Test code
│  ├─ integration/   # Integration tests
│  └─ modules/       # Module tests
├─ .gitattributes    # Git attributes
├─ .metadata         # Flutter project metadata
├─ AGENTS.md         # Agent configuration
├─ BUILD_INSTRUCTIONS.md # Build instructions
├─ LICENSE           # License file
├─ README.md         # Project documentation
├─ pubspec.yaml      # Project dependencies
└─ CHANGELOG.md      # Version changelog
```

## Installation

### System Requirements

- **OS**: Windows 10/11 (64-bit)
- **.NET Framework**: 4.8 or higher
- **Memory**: At least 4GB RAM
- **Disk Space**: At least 100MB available disk space
- **CPU**: Processor supporting SSE2 instruction set

### Development Setup

1. **Install Flutter SDK**

   ```bash
   # Download Flutter SDK 3.x from https://flutter.dev
   # Extract to a suitable directory (e.g., c:\flutter)
   # Add Flutter bin to system PATH
   ```

2. **Install Development Tools**

   - **Visual Studio Code**: Install Flutter and Dart extensions
   - **Visual Studio 2022**: Install "Desktop development with C++" workload

3. **Clone Repository**

   ```bash
   git clone https://github.com/sutchan/SysMaster-Pro.git
   cd SysMaster-Pro
   ```

4. **Install Dependencies**

   ```bash
   flutter pub get
   ```

### Build and Run

```bash
# Run Windows version
flutter run -d windows

# Build release version
flutter build windows --release
```

## Code Standards

- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart)
- Run `flutter format .` to format code
- Run `flutter analyze` to analyze code
- Core module test coverage target: > 85%

## Contributing

We welcome community contributions. Please follow these steps:

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature-name`
3. Make your changes and add tests
4. Run tests: `flutter test`
5. Format code: `flutter format .`
6. Analyze code: `flutter analyze`
7. Commit your changes
8. Push to your fork and create a Pull Request

## License

SysMaster-Pro is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Version History

See [CHANGELOG.md](CHANGELOG.md) for detailed version history.

## Contact

- **Project URL**: [GitHub](https://github.com/sutchan/SysMaster-Pro)
- **Issues**: [GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)
- **Developer**: Sut

---

**SysMaster-Pro** - Make your Windows system more efficient and stable!
