// 文件名: c_drive_cleaner_screen.dart
// 版本: 1.0.0
// 更新日期: 2026-01-10 23:00
// 作者: Sut
// 描述: C 盘清理工具页面

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/system_cleaner.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';

class CDriveCleanerScreen extends StatefulWidget {
  const CDriveCleanerScreen({super.key});

  @override
  _CDriveCleanerScreenState createState() => _CDriveCleanerScreenState();
}

class _CDriveCleanerScreenState extends State<CDriveCleanerScreen> {
  final SystemCleaner _systemCleaner = SystemCleaner();
  bool _isScanning = false;
  bool _isCleaning = false;
  double _progress = 0.0;
  String _status = '准备就绪';
  DiskAnalysisResult? _analysisResult;
  CleanupResult? _cleanupResult;
  List<String> _suggestions = [];
  
  // 清理选项
  bool _includeTemporaryFiles = true;
  bool _includeCacheFiles = true;
  bool _includeLogFiles = true;
  bool _includeBrowserCache = true;
  bool _includeWindowsUpdateTemp = true;
  bool _includeAppTempFiles = true;
  bool _includeDiagnosticLogs = true;
  bool _includeDownloadCache = true;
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
      final suggestions = await _systemCleaner.getCDriveCleanupSuggestions();
      setState(() {
        _suggestions = suggestions;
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
      final result = await _systemCleaner.scanCDrive();
      setState(() {
        _analysisResult = result;
        _isScanning = false;
        _status = '扫描完成';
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
      final result = await _systemCleaner.cleanupCDrive(
        includeTemporaryFiles: _includeTemporaryFiles,
        includeCacheFiles: _includeCacheFiles,
        includeLogFiles: _includeLogFiles,
        includeBrowserCache: _includeBrowserCache,
        includeWindowsUpdateTemp: _includeWindowsUpdateTemp,
        includeAppTempFiles: _includeAppTempFiles,
        includeDiagnosticLogs: _includeDiagnosticLogs,
        includeDownloadCache: _includeDownloadCache,
        includeRecycleBin: _includeRecycleBin,
      );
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
                              Text('文件数量: ${_cleanupResult!.fileCount}'),
                              Text('释放空间: ${(_cleanupResult!.freedSpace / 1024 / 1024).toStringAsFixed(2)} MB'),
                              Text('成功: ${_cleanupResult!.successCount}'),
                              Text('失败: ${_cleanupResult!.failedCount}'),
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
                        title: Text('诊断日志'),
                        value: _includeDiagnosticLogs,
                        onChanged: (value) => setState(() => _includeDiagnosticLogs = value!),
                      ),
                      CheckboxListTile(
                        title: Text('下载缓存'),
                        value: _includeDownloadCache,
                        onChanged: (value) => setState(() => _includeDownloadCache = value!),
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
              
              // 扫描结果
              if (_analysisResult != null)
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'C 盘分析结果',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Text('总大小: ${(_analysisResult!.totalSize / 1024 / 1024 / 1024).toStringAsFixed(2)} GB'),
                        Text('已使用: ${(_analysisResult!.usedSize / 1024 / 1024 / 1024).toStringAsFixed(2)} GB'),
                        Text('可用: ${(_analysisResult!.freeSize / 1024 / 1024 / 1024).toStringAsFixed(2)} GB'),
                        Text('使用率: ${(_analysisResult!.usedSize / _analysisResult!.totalSize * 100).toStringAsFixed(1)}%'),
                        SizedBox(height: 10),
                        Text('大文件数量: ${_analysisResult!.largeFiles.length}'),
                        Text('重复文件组: ${_analysisResult!.duplicateFiles.length}'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
