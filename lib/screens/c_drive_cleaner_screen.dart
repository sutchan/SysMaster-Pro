// C盘清理页面
// 文件版本: 1.0.14
// 更新日期: 2026-03-01 15:30
// 作者: Sut
// 功能: C盘清理工具的用户界面
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/file/c_drive_cleaner_service.dart';
import '../models/system_cleanup.dart';

class CDriveCleanerScreen extends StatefulWidget {
  const CDriveCleanerScreen({super.key});

  @override
  State<CDriveCleanerScreen> createState() => _CDriveCleanerScreenState();
}

class _CDriveCleanerScreenState extends State<CDriveCleanerScreen> {
  final CDriveCleanerService _cleanerService = CDriveCleanerService();
  
  // 状态
  bool _isScanning = false;
  bool _isCleaning = false;
  double _scanProgress = 0.0;
  double _cleanProgress = 0.0;
  CDriveScanResult? _scanResult;
  CDriveCleanupResult? _cleanupResult;
  DiskUsage? _cDriveUsage;
  
  // 清理选项
  bool _cleanTempFiles = true;
  bool _cleanCacheFiles = true;
  bool _cleanLogFiles = true;
  bool _cleanBrowserCache = true;
  bool _cleanWindowsUpdateTemp = true;
  bool _cleanAppTempFiles = true;
  bool _cleanLargeFiles = false;
  bool _cleanDuplicateFiles = false;
  bool _emptyRecycleBin = true;
  
  // 选中的大文件
  final List<LargeFile> _selectedLargeFiles = [];
  
  // 选中的重复文件组
  final List<DuplicateFileGroup> _selectedDuplicateFiles = [];
  
  @override
  void initState() {
    super.initState();
    _initializeService();
    _getCDriveUsage();
  }
  
  // 初始化服务
  Future<void> _initializeService() async {
    await _cleanerService.initialize();
    _cleanerService.setProgressCallback((progress) {
      setState(() {
        _cleanProgress = progress;
      });
    });
  }
  
  // 获取 C 盘使用情况
  Future<void> _getCDriveUsage() async {
    final usage = await _cleanerService.getCDriveUsage();
    setState(() {
      _cDriveUsage = usage;
    });
  }
  
  // 开始扫描
  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanResult = null;
      _cleanupResult = null;
    });
    
    // 模拟扫描进度
    final progressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _scanProgress += 0.1;
        if (_scanProgress >= 1.0) {
          _scanProgress = 1.0;
          timer.cancel();
        }
      });
    });
    
    try {
      final result = await _cleanerService.scanCDrive();
      setState(() {
        _scanResult = result;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('扫描失败: $e')),
      );
    } finally {
      progressTimer.cancel();
      setState(() {
        _isScanning = false;
        _scanProgress = 1.0;
      });
    }
  }
  
  // 开始清理
  Future<void> _startCleanup() async {
    if (_scanResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先扫描 C 盘')),
      );
      return;
    }
    
    setState(() {
      _isCleaning = true;
      _cleanProgress = 0.0;
      _cleanupResult = null;
    });
    
    try {
      final options = CDriveCleanupOptions(
        cleanTempFiles: _cleanTempFiles,
        cleanCacheFiles: _cleanCacheFiles,
        cleanLogFiles: _cleanLogFiles,
        cleanBrowserCache: _cleanBrowserCache,
        cleanWindowsUpdateTemp: _cleanWindowsUpdateTemp,
        cleanAppTempFiles: _cleanAppTempFiles,
        cleanLargeFiles: _cleanLargeFiles,
        cleanDuplicateFiles: _cleanDuplicateFiles,
        emptyRecycleBin: _emptyRecycleBin,
        tempFiles: _cleanTempFiles ? _scanResult!.tempFiles : [],
        cacheFiles: _cleanCacheFiles ? _scanResult!.cacheFiles : [],
        logFiles: _cleanLogFiles ? _scanResult!.logFiles : [],
        browserCache: _cleanBrowserCache ? _scanResult!.browserCache : [],
        windowsUpdateTemp: _cleanWindowsUpdateTemp ? _scanResult!.windowsUpdateTemp : [],
        appTempFiles: _cleanAppTempFiles ? _scanResult!.appTempFiles : [],
        largeFiles: _cleanLargeFiles ? _selectedLargeFiles : [],
        duplicateFiles: _cleanDuplicateFiles ? _selectedDuplicateFiles : [],
      );
      
      final result = await _cleanerService.cleanupCDrive(options);
      setState(() {
        _cleanupResult = result;
      });
      
      // 更新 C 盘使用情况
      await _getCDriveUsage();
      
      // 显示清理结果
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('清理完成！释放了 ${result.freedSpaceString} 空间'),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('清理失败: $e')),
      );
    } finally {
      setState(() {
        _isCleaning = false;
      });
    }
  }
  
  // 格式化文件大小
  String _formatFileSize(int size) {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(2)} KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
  
  // 显示大文件选择对话框
  void _showLargeFilesDialog() {
    if (_scanResult?.largeFiles.isEmpty ?? true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('未发现大文件')),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('选择要清理的大文件'),
          content: SizedBox(
            width: 600,
            height: 400,
            child: ListView.builder(
              itemCount: _scanResult!.largeFiles.length,
              itemBuilder: (context, index) {
                final file = _scanResult!.largeFiles[index];
                final isSelected = _selectedLargeFiles.contains(file);
                
                return CheckboxListTile(
                  title: Text(file.name),
                  subtitle: Text('${_formatFileSize(file.size)} - ${file.path}'),
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedLargeFiles.add(file);
                      } else {
                        _selectedLargeFiles.remove(file);
                      }
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }
  
  // 显示重复文件选择对话框
  void _showDuplicateFilesDialog() {
    if (_scanResult?.duplicateFiles.isEmpty ?? true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('未发现重复文件')),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('选择要清理的重复文件'),
          content: SizedBox(
            width: 600,
            height: 400,
            child: ListView.builder(
              itemCount: _scanResult!.duplicateFiles.length,
              itemBuilder: (context, index) {
                final group = _scanResult!.duplicateFiles[index];
                final isSelected = _selectedDuplicateFiles.contains(group);
                
                return ExpansionTile(
                  title: Text('文件组 ${index + 1} (${group.files.length}个文件，${_formatFileSize(group.size)})'),
                  subtitle: Text('哈希值: ${group.hash}'),
                  children: [
                    ...group.files.map((file) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        child: Text('${file.name} - ${file.path}'),
                      );
                    }),
                  ],
                  leading: Checkbox(
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedDuplicateFiles.add(group);
                        } else {
                          _selectedDuplicateFiles.remove(group);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }
  
  @override
  void dispose() {
    _cleanerService.close();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('C 盘清理工具'),
        backgroundColor: Colors.blue.shade600,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // C 盘使用情况
              _buildCDriveUsageSection(),
              
              const SizedBox(height: 20),
              
              // 扫描按钮
              _buildScanSection(),
              
              const SizedBox(height: 20),
              
              // 扫描结果
              if (_scanResult != null) _buildScanResultsSection(),
              
              const SizedBox(height: 20),
              
              // 清理选项
              if (_scanResult != null) _buildCleanupOptionsSection(),
              
              const SizedBox(height: 20),
              
              // 清理按钮
              if (_scanResult != null) _buildCleanupSection(),
              
              const SizedBox(height: 20),
              
              // 清理结果
              if (_cleanupResult != null) _buildCleanupResultsSection(),
            ],
          ),
        ),
      ),
    );
  }
  
  // C 盘使用情况
  Widget _buildCDriveUsageSection() {
    if (_cDriveUsage == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    
    final usedPercentage = _cDriveUsage!.totalSize > 0 
        ? (_cDriveUsage!.usedSize / _cDriveUsage!.totalSize) * 100 
        : 0;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'C 盘使用情况',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: usedPercentage / 100,
              backgroundColor: Colors.grey.shade200,
              color: usedPercentage > 80 ? Colors.red : Colors.blue,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('已用: ${_formatFileSize(_cDriveUsage!.usedSize)}'),
                Text('可用: ${_formatFileSize(_cDriveUsage!.freeSize)}'),
                Text('总计: ${_formatFileSize(_cDriveUsage!.totalSize)}'),
              ],
            ),
            Text('使用率: ${usedPercentage.toStringAsFixed(1)}%'),
          ],
        ),
      ),
    );
  }
  
  // 扫描部分
  Widget _buildScanSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '扫描 C 盘',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('扫描 C 盘中的冗余文件，包括临时文件、缓存、日志等'),
            const SizedBox(height: 20),
            if (_isScanning)
              Column(
                children: [
                  LinearProgressIndicator(value: _scanProgress),
                  const SizedBox(height: 10),
                  Text('正在扫描... ${(_scanProgress * 100).toStringAsFixed(0)}%'),
                ],
              )
            else
              Center(
                child: ElevatedButton.icon(
                  onPressed: _startScan,
                  icon: const Icon(Icons.search),
                  label: const Text('开始扫描 C 盘'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  // 扫描结果
  Widget _buildScanResultsSection() {
    final result = _scanResult!;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '扫描结果',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // 总览
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('总文件数', '${result.totalFiles} 个'),
                _buildStatCard('可释放空间', _formatFileSize(result.totalJunkSize)),
                _buildStatCard('扫描时间', '${result.scanTime.inSeconds} 秒'),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // 详细分类
            const Text('文件分类:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            _buildFileCategory('临时文件', result.tempFilesSize, result.tempFiles.length),
            _buildFileCategory('缓存文件', result.cacheFilesSize, result.cacheFiles.length),
            _buildFileCategory('日志文件', result.logFilesSize, result.logFiles.length),
            _buildFileCategory('浏览器缓存', result.browserCacheSize, result.browserCache.length),
            _buildFileCategory('系统更新临时文件', result.windowsUpdateTempSize, result.windowsUpdateTemp.length),
            _buildFileCategory('应用临时文件', result.appTempFilesSize, result.appTempFiles.length),
            _buildFileCategory('大文件 (100MB+)', result.largeFilesSize, result.largeFiles.length),
            _buildFileCategory('重复文件', result.duplicateFilesSize, result.duplicateFiles.length),
            _buildFileCategory('回收站', result.recycleBinSize, 0),
          ],
        ),
      ),
    );
  }
  
  // 统计卡片
  Widget _buildStatCard(String title, String value) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.blue)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
  
  // 文件分类项
  Widget _buildFileCategory(String name, int size, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name),
          Text('${_formatFileSize(size)} ($count个文件)'),
        ],
      ),
    );
  }
  
  // 清理选项
  Widget _buildCleanupOptionsSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '清理选项',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            CheckboxListTile(
              title: const Text('清理临时文件'),
              value: _cleanTempFiles,
              onChanged: (value) => setState(() => _cleanTempFiles = value!),
            ),
            CheckboxListTile(
              title: const Text('清理缓存文件'),
              value: _cleanCacheFiles,
              onChanged: (value) => setState(() => _cleanCacheFiles = value!),
            ),
            CheckboxListTile(
              title: const Text('清理日志文件'),
              value: _cleanLogFiles,
              onChanged: (value) => setState(() => _cleanLogFiles = value!),
            ),
            CheckboxListTile(
              title: const Text('清理浏览器缓存'),
              value: _cleanBrowserCache,
              onChanged: (value) => setState(() => _cleanBrowserCache = value!),
            ),
            CheckboxListTile(
              title: const Text('清理系统更新临时文件'),
              value: _cleanWindowsUpdateTemp,
              onChanged: (value) => setState(() => _cleanWindowsUpdateTemp = value!),
            ),
            CheckboxListTile(
              title: const Text('清理应用临时文件'),
              value: _cleanAppTempFiles,
              onChanged: (value) => setState(() => _cleanAppTempFiles = value!),
            ),
            CheckboxListTile(
              title: const Text('清理大文件'),
              value: _cleanLargeFiles,
              onChanged: (value) {
                setState(() => _cleanLargeFiles = value!);
                if (value == true) {
                  _showLargeFilesDialog();
                }
              },
            ),
            CheckboxListTile(
              title: const Text('清理重复文件'),
              value: _cleanDuplicateFiles,
              onChanged: (value) {
                setState(() => _cleanDuplicateFiles = value!);
                if (value == true) {
                  _showDuplicateFilesDialog();
                }
              },
            ),
            CheckboxListTile(
              title: const Text('清空回收站'),
              value: _emptyRecycleBin,
              onChanged: (value) => setState(() => _emptyRecycleBin = value!),
            ),
          ],
        ),
      ),
    );
  }
  
  // 清理部分
  Widget _buildCleanupSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '执行清理',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('点击下方按钮开始清理选中的文件'),
            const SizedBox(height: 20),
            
            if (_isCleaning)
              Column(
                children: [
                  LinearProgressIndicator(value: _cleanProgress),
                  const SizedBox(height: 10),
                  Text('正在清理... ${(_cleanProgress * 100).toStringAsFixed(0)}%'),
                ],
              )
            else
              Center(
                child: ElevatedButton.icon(
                  onPressed: _startCleanup,
                  icon: const Icon(Icons.delete),
                  label: const Text('开始清理'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  // 清理结果
  Widget _buildCleanupResultsSection() {
    final result = _cleanupResult!;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '清理结果',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('释放空间', result.freedSpaceString),
                _buildStatCard('成功清理', '${result.totalFilesCleaned} 个文件'),
                _buildStatCard('清理时间', '${result.cleanupTime.inSeconds} 秒'),
              ],
            ),
            
            if (result.totalFailed > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  '失败: ${result.totalFailed} 个文件',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            
            if (result.errors.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ExpansionTile(
                  title: const Text('错误详情', style: TextStyle(color: Colors.red)),
                  children: result.errors.map((error) => Text(error)).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
