// 文件名: c_drive_cleaner_screen.dart
// 版本: 1.0.0
// 更新日期: 2026-01-10 23:00
// 作者: Sut
// 描述: C 盘清理工具页面

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/services/c_drive_cleaner_service.dart';

class CDriveCleanerScreen extends StatefulWidget {
  const CDriveCleanerScreen({super.key});

  @override
  _CDriveCleanerScreenState createState() => _CDriveCleanerScreenState();
}

class _CDriveCleanerScreenState extends State<CDriveCleanerScreen> {
  final CDriveCleanerService _systemCleaner = CDriveCleanerService();
  bool _isScanning = false;
  bool _isCleaning = false;
  double _progress = 0.0;
  String _status = '准备就绪';
  CDriveCleanupResult? _cleanupResult;
  List<String> _suggestions = [];
  
  // 清理选项
  bool _includeTemporaryFiles = true;
  bool _includeCacheFiles = true;
  bool _includeLogFiles = true;
  bool _includeBrowserCache = true;
  bool _includeWindowsUpdateTemp = true;
  bool _includeAppTempFiles = true;
  bool _includeRecycleBin = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _systemCleaner.initialize();
    _systemCleaner.setProgressCallback((progress) {
      setState(() {
        _progress = progress;
      });
    });
    // 获取清理建议
    await _getSuggestions();
  }

  Future<void> _getSuggestions() async {
    try {
      setState(() {
        _status = '获取清理建议...';
      });
      // 模拟获取清理建议
      // 实际应用中应该实现具体的建议逻辑
      _suggestions = [
        '清理临时文件可以释放大量空间',
        '浏览器缓存可能占用较多空间',
        '系统更新临时文件可以安全删除',
      ];
      setState(() {
        _status = '准备就绪';
      });
    } catch (e) {
      setState(() {
        _status = '获取建议失败';
        _suggestions = ['获取清理建议失败，请检查系统状态'];
      });
    }
  }

  Future<void> _scanCDrive() async {
    try {
      setState(() {
        _isScanning = true;
        _status = '正在扫描 C 盘...';
        _progress = 0.0;
      });
      // 获取 C 盘使用情况
      final diskUsage = await _systemCleaner.getCDriveUsage();
      setState(() {
        _isScanning = false;
        _status = '扫描完成';
        // 显示磁盘使用情况
        _suggestions.add('C 盘总大小: ${(diskUsage.totalSize / 1024 / 1024 / 1024).toStringAsFixed(2)} GB');
        _suggestions.add('已使用: ${(diskUsage.usedSize / 1024 / 1024 / 1024).toStringAsFixed(2)} GB');
        _suggestions.add('可用: ${(diskUsage.freeSize / 1024 / 1024 / 1024).toStringAsFixed(2)} GB');
      });
    } catch (e) {
      setState(() {
        _isScanning = false;
        _status = '扫描失败';
      });
    }
  }

  Future<void> _cleanupCDrive() async {
    try {
      setState(() {
        _isCleaning = true;
        _status = '正在清理 C 盘...';
        _progress = 0.0;
      });
      // 创建清理选项
      final options = CDriveCleanupOptions(
        cleanTempFiles: _includeTemporaryFiles,
        cleanCacheFiles: _includeCacheFiles,
        cleanLogFiles: _includeLogFiles,
        cleanBrowserCache: _includeBrowserCache,
        cleanWindowsUpdateTemp: _includeWindowsUpdateTemp,
        cleanAppTempFiles: _includeAppTempFiles,
        cleanLargeFiles: false, // 暂不支持
        cleanDuplicateFiles: false, // 暂不支持
        emptyRecycleBin: _includeRecycleBin,
      );
      final result = await _systemCleaner.cleanupCDrive(options);
      setState(() {
        _cleanupResult = result;
        _isCleaning = false;
        _status = '清理完成';
      });
      // 重新获取清理建议
      await _getSuggestions();
    } catch (e) {
      setState(() {
        _isCleaning = false;
        _status = '清理失败';
      });
    }
  }

  @override
  void dispose() {
    _systemCleaner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('C 盘清理工具'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 状态和进度
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '状态: $_status',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      if (_isScanning || _isCleaning)
                        LinearProgressIndicator(value: _progress),
                      if (_cleanupResult != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('清理结果:'),
                              Text('文件数量: ${_cleanupResult!.totalFilesCleaned}'),
                              Text('释放空间: ${(_cleanupResult!.totalFreedSpace / 1024 / 1024).toStringAsFixed(2)} MB'),
                              Text('成功: ${_cleanupResult!.totalFilesCleaned}'),
                              Text('失败: ${_cleanupResult!.totalFailed}'),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              
              // 清理建议
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '清理建议',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      if (_suggestions.isNotEmpty)
                        Column(
                          children: _suggestions.map((suggestion) => 
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.blue),
                                  SizedBox(width: 10),
                                  Expanded(child: Text(suggestion)),
                                ],
                              ),
                            )
                          ).toList(),
                        ),
                      if (_suggestions.isEmpty)
                        Text('暂无建议'),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              
              // 清理选项
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '清理选项',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      CheckboxListTile(
                        title: Text('临时文件'),
                        value: _includeTemporaryFiles,
                        onChanged: (value) => setState(() => _includeTemporaryFiles = value!),
                      ),
                      CheckboxListTile(
                        title: Text('缓存文件'),
                        value: _includeCacheFiles,
                        onChanged: (value) => setState(() => _includeCacheFiles = value!),
                      ),
                      CheckboxListTile(
                        title: Text('日志文件'),
                        value: _includeLogFiles,
                        onChanged: (value) => setState(() => _includeLogFiles = value!),
                      ),
                      CheckboxListTile(
                        title: Text('浏览器缓存'),
                        value: _includeBrowserCache,
                        onChanged: (value) => setState(() => _includeBrowserCache = value!),
                      ),
                      CheckboxListTile(
                        title: Text('系统更新临时文件'),
                        value: _includeWindowsUpdateTemp,
                        onChanged: (value) => setState(() => _includeWindowsUpdateTemp = value!),
                      ),
                      CheckboxListTile(
                        title: Text('应用程序临时文件'),
                        value: _includeAppTempFiles,
                        onChanged: (value) => setState(() => _includeAppTempFiles = value!),
                      ),
                      CheckboxListTile(
                        title: Text('回收站'),
                        value: _includeRecycleBin,
                        onChanged: (value) => setState(() => _includeRecycleBin = value!),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              
              // 操作按钮
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: _isScanning ? null : _scanCDrive,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    child: Text('扫描 C 盘'),
                  ),
                  ElevatedButton(
                    onPressed: _isCleaning ? null : _cleanupCDrive,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    child: Text('清理 C 盘'),
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
