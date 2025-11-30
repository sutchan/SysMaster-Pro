/// 文件名: about_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 关于页面，显示应用程序信息
/// 作者: Sut

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('关于'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 应用图标和名称
            Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.shield,
                      size: 80.0,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 16.0),
                    Text(
                      'SysMaster Pro',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      '系统优化大师',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16.0),
                    Text(
                      '版本 1.0.6',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24.0),

            // 应用描述
            Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '应用描述',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12.0),
                    const Text(
                      'SysMaster Pro 是一个专注于 Windows 系统的专用性能及编码优化工具，提供功能监控、内存清理、系统维护等功能。',
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16.0),

            // 项目信息
            Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '项目信息',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12.0),
                    _buildInfoRow(
                      context,
                      icon: Icons.code,
                      label: '开源仓库',
                      value: 'GitHub',
                      url: 'https://github.com/sutchan',
                    ),
                    _buildDivider(),
                    _buildInfoRow(
                      context,
                      icon: Icons.person,
                      label: '作者',
                      value: 'Sut',
                    ),
                    _buildDivider(),
                    _buildInfoRow(
                      context,
                      icon: Icons.calendar_today,
                      label: '更新日期',
                      value: '2025-11-30',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16.0),

            // 技术栈
            Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '技术栈',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12.0),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        _buildTechBadge('Flutter'),
                        _buildTechBadge('Dart'),
                        _buildTechBadge('Windows'),
                        _buildTechBadge('系统优化'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16.0),

            // 版权信息
            Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      '版权信息',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12.0),
                    const Text(
                      '© 2025 Sut. 保留所有权利。',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      '本项目采用 Flutter 框架开发，是一个特色鲜明、功能全面的系统优化工具。',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24.0),
          ],
        ),
      ),
    );
  }

  /// 构建信息行
  Widget _buildInfoRow(BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    String? url,
  }) {
    return InkWell(
      onTap: url != null ? () => _launchUrl(url) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.0,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 12.0),
            Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: url != null ? Theme.of(context).primaryColor : null,
                      decoration: url != null ? TextDecoration.underline : null,
                    ),
              ),
            ),
            if (url != null)
              Icon(
                Icons.open_in_new,
                size: 16.0,
                color: Theme.of(context).primaryColor,
              ),
          ],
        ),
      ),
    );
  }

  /// 构建分隔线
  Widget _buildDivider() {
    return const Divider(
      height: 1.0,
      color: Colors.grey,
      thickness: 0.5,
    );
  }

  /// 构建技术栈徽章
  Widget _buildTechBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: Colors.blue[100],
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.blue,
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// 启动URL
  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
