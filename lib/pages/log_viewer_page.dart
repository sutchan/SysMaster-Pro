/ 文件鍚? log_viewer_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-10
// 作者? Sut
// 描述: 鏃ュ織鏌ョ湅页面锛岀敤浜庢樉绀虹郴缁熸棩蹇楀唴瀹?
import 'package:flutter/material.dart';
import 'dart:io';
import '../modules/log_manager.dart';
// 鏃ュ織鏌ョ湅页面
class LogViewerPage extends StatefulWidget {
  const LogViewerPage({Key? key}) : super(key: key);
  @override
  LogViewerPageState createState() => LogViewerPageState();
}
class LogViewerPageState extends State<LogViewerPage> {
  final ScrollController _scrollController = ScrollController();
  final LogManager _logManager = LogManager();
  String _logContent = '';
  bool _isLoading = false;
  @override
  void initState() {
    super.initState();
    _loadLogContent();
  }
  // 加载鏃ュ織鍐呭
  Future<void> _loadLogContent() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final logFilePath = _logManager.logFilePath;
      if (logFilePath.isNotEmpty && File(logFilePath).existsSync()) {
        final file = File(logFilePath);
        final content = await file.readAsString();
        setState(() {
          _logContent = content;
        });
        // 婊氬姩鍒板簳閮?
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController
                .jumpTo(_scrollController.position.maxScrollExtent);
          }
        });
      }
    } catch (e) {
      setState(() {
        _logContent = '加载鏃ュ織文件错误: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  // 刷新鏃ュ織鍐呭
  Future<void> _refreshLogContent() async {
    await _loadLogContent();
  }
  // 清空鏃ュ織文件
  Future<void> _clearLogFile() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('纭清空'),
          content: const Text('确认瑕佹竻绌烘棩蹇楁枃浠跺悧锛熸鎿嶄綔涓嶅彲鎾ら攢銆?),
          actions: <Widget>[
            TextButton(
              child: const Text('取消'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: const Text('确认'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    if (confirm == true) {
      try {
        final logFilePath = _logManager.logFilePath;
        if (logFilePath.isNotEmpty && File(logFilePath).existsSync()) {
          await File(logFilePath).writeAsString('');
          await _loadLogContent();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('鏃ュ織文件宸叉竻绌?)),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('清空鏃ュ織文件错误: $e')),
          );
        }
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鏃ュ織鏌ョ湅器),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshLogContent,
          ),
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _isLoading ? null : _clearLogFile,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              controller: _scrollController,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SelectableText(
                  _logContent.isEmpty ? '鏆傛棤鏃ュ織鍐呭' : _logContent,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12.0),
                ),
              ),
            ),
    );
  }
}
