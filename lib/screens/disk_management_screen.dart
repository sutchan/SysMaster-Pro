// 文件 disk_management_screen.dart
// 版本: 1.0.12
// 更新日期: 2026-01-01 13:00
// 作者: Sut
// 描述: 磁盘管理屏幕组件，用于显示磁盘使用状态和提供磁盘管理功能

import 'dart:math';
import 'package:flutter/material.dart';
import '../modules/disk_space_analyzer.dart';
import '../models/disk_info.dart';
import 'package:fl_chart/fl_chart.dart';

/// 磁盘管理屏幕
class DiskManagementScreen extends StatefulWidget {
  const DiskManagementScreen({Key? key}) : super(key: key);

  @override
  DiskManagementScreenState createState() => DiskManagementScreenState();
}

class DiskManagementScreenState extends State<DiskManagementScreen> {
  /// 磁盘空间分析器实例
  final DiskSpaceAnalyzer _diskSpaceAnalyzer = DiskSpaceAnalyzer();

  /// 磁盘列表
  List<DiskInfo>? _disks;

  /// 是否正在加载磁盘信息
  bool _isLoading = false;

  @override
  void init