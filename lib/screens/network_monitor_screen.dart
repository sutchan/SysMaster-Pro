import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../providers/network_monitor_provider.dart';

class NetworkMonitorScreen extends StatefulWidget {
  const NetworkMonitorScreen({super.key});

  @override
  State<NetworkMonitorScreen> createState() => _NetworkMonitorScreenState();
}

class _NetworkMonitorScreenState extends State<NetworkMonitorScreen> {
  // 缂傚啯鍨圭划璺好规笟鈧崳娲储閸℃钑夋暟鎹?  List<NetworkTrafficPoint> _downloadHistory = [];
  List<NetworkTrafficPoint> _uploadHistory = [];
  // 闂傚嫭鍔曢崺妤呭储閸℃钑夋暟鎹柣鎰潐閺嗙喖鏌?  final int _maxHistoryPoints = 30;
  Timer? _refreshTimer;
  // 闂佹寧鐟ㄩ銈嗙┍閳╁啩绱?  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // 闁告帗绻傞～鎰板礌閺嵮冨潑闁告瑥寮堕弳鐔煎箲?    _initializeHistoryData();
    // 璁剧疆鏁版嵁閺囧瓨鏌婇悗瑙勭濡炲倿宕?    _startDataRefresh();
  }

  @override
  void dispose() {
    // 娓呯悊閻庤纰嶅鍌炲闯?    _refreshTimer?.cancel();
    super.dispose();
  }

  void _initializeHistoryData() {
    // 闁告帗绻傞～鎰板礌閺嵮冨潑闁告瑥寮堕弳鐔煎箲椤旀儳浠?    final now = DateTime.now();
    _downloadHistory = List.generate(
        _maxHistoryPoints,
        (index) => NetworkTrafficPoint(
            now.subtract(Duration(seconds: _maxHistoryPoints - 1 - index)), 0));
    _uploadHistory = List.generate(
        _maxHistoryPoints,
        (index) => NetworkTrafficPoint(
            now.subtract(Duration(seconds: _maxHistoryPoints - 1 - index)), 0));
  }

  void _startDataRefresh() {
    // 婵絽绻掗～妤佹纯閺傜増绋夐埀顒€鈻庨埄鍐╂闁?    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateNetworkData();
    });
  }

  void _updateNetworkData() {
    if (!mounted) return;
    
    try {
      // 闁兼儳鍢茶ぐ鍥╃磾閹寸姷鎹曢柣鈺傚灦鐢爼骞撻幇顏嗚繑闁?      final networkProvider = Provider.of<NetworkMonitorProvider>(context, listen: false);
      
      setState(() {
        _errorMessage = null;
        
        // 缂佸顭峰▍搴ㄥ嫉閳ь剟寮濞堟垶鏆熼幑顕€鎮?        if (_downloadHistory.length >= _maxHistoryPoints) {
          _downloadHistory.removeAt(0);
          _uploadHistory.removeAt(0);
        }

        // 婵烇綀顕ф慨鐐哄棘閻楀牊娈堕柟璇″枤閸嬶綁鏁嶇仦鐓庘枏闁活潿鍔嶈ぐ浣圭瑹濞戞壕鍋撻崨顒冨幀闁汇劌瀚﹢锛勨偓鍦仦閺嗙喖骞?        final now = DateTime.now();
        final downloadRate = networkProvider.getTotalDownloadRate();
        final uploadRate = networkProvider.getTotalUploadRate();
        
        _downloadHistory.add(NetworkTrafficPoint(now, downloadRate.toInt()));
        _uploadHistory.add(NetworkTrafficPoint(now, uploadRate.toInt()));
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = '闁兼儳鍢茶ぐ鍥╃磾閹寸姷鎹曟暟鎹柨娆掝嚖: $e';
        });
      }
    }
  }

  // _formatSpeed闁哄倽顫夌涵璺侯啅閼碱儷鈺呮⒔閵堝繒绀夐柛銉уС鐠愮兇etworkMonitorProvider濞戞搩鍘介惀鍛村嫉婢跺本绁查幖瀛樻⒒濞堟吇etter

  @override
  Widget build(BuildContext context) {
    // 闁兼儳鍢茶ぐ鍥╃磾閹寸姷鎹曢柣鈺傚灦鐢爼骞撻幇顏嗚繑闁?    return Consumer<NetworkMonitorProvider>(
      builder: (context, networkProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('缂傚啯鍨圭划鍫曟儎閹寸偛浠?),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  networkProvider.reinitialize();
                  _updateNetworkData();
                },
                tooltip: '閺囧瓨鏌婃暟鎹?,
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 闁哄嫬澧介妵姘舵煥濞嗘帩鍤栧ǎ鍥ｅ墲娴煎懘鏁嶉崼婵愭搐闁哄绮嶅﹢渚€鏁?                if (_errorMessage != null)
                  Card(
                    color: Colors.red.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        _errorMessage!, 
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                
                // 缂傚啯鍨圭划鍫曟偐閼哥鍋撴担璇℃搐閻?                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('缂傚啯鍨圭划鍫曟偐閼哥鍋撴担璇℃搐閻?,
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            ElevatedButton(
                              onPressed: () {
                                // 闂侇偆鍠庣€瑰啿霉鐎ｎ厾妲搁柛鏃傚枙閸忔﹢寮抽崒娑欏紦閻庡湱鍋熼獮?                              },
                              child: const Text('婵炴潙顑夐埀?),
                            )
                          ],
                        ),

                        const SizedBox(height: 16),

                        // 缂傚啯鍨圭划鑸垫交閻愭潙澶嶉柣妯垮煐閳?                        Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: networkProvider.getActiveNetworkInterfaces().isNotEmpty ? Colors.green : Colors.red, // 闁哄牆顦板鍧楀礉閵婏箑澶嶉柛娆欑稻濡绮堥搹纭呴浌闁肩顕滅槐婵嬪触閿曗偓閸垳鐥姀锝咁棌
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '缂傚啯鍨圭划鍫曟偐閼哥鍋? ${networkProvider.getActiveNetworkInterfaces().isNotEmpty ? '鐎规瓕灏换娑㈠箳? : '闁哄牜浜ｇ换娑㈠箳?}',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // 闂侇偆鍠庣€规娊骞愰崶銊у灱
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildSpeedMetric(
                                '濞戞挸顑堝ù鍥焻閻斿嘲顔?,
                                networkProvider.formatNetworkRate(networkProvider.getTotalDownloadRate()),
                                Colors.blue),
                            _buildSpeedMetric(
                                '濞戞挸锕ｇ槐鍫曟焻閻斿嘲顔?,
                                networkProvider.formatNetworkRate(networkProvider.getTotalUploadRate()),
                                Colors.green),
                            _buildSpeedMetric(
                                '闁诡剝顔婄粭鍛姜?, 
                                networkProvider.formatNetworkTraffic(networkProvider.totalDownloadBytes),
                                Colors.purple),
                            _buildSpeedMetric(
                                '闁诡剝顔婄粭鍌涘?, 
                                networkProvider.formatNetworkTraffic(networkProvider.totalUploadBytes),
                                Colors.orange),
                          ],
                        )\n                  ],\n                ),\n              ),\n            ),\n\n            const SizedBox(height: 24),\n\n            // 婵炵繝绶氶崳娲儎閹寸偛浠橀柛銉﹀礃閵嗗儨n            Card(\n              elevation: 4,\n              child: Padding(\n                padding: const EdgeInsets.all(16.0),\n                child: Column(\n                  crossAxisAlignment: CrossAxisAlignment.start,\n                  children: [\n                    const Text('閻庡湱鍋炲鍌毭规笟鈧崳娲儎閹寸偛浠?,\n                        style: TextStyle(\n                            fontSize: 18, fontWeight: FontWeight.bold)),\n                    const SizedBox(height: 16),\n\n                    // 婵炵繝绶氶崳娲炊閹规劑鈧儨n                    SizedBox(\n                      height: 200,\n                      child: CustomPaint(\n                        painter: TrafficChartPainter(\n                          downloadData: _downloadHistory,\n                          uploadData: _uploadHistory,\n                          downloadColor: Colors.blue,\n                          uploadColor: Colors.green,\n                        ),\n                      ),\n                    ),\n\n                    const SizedBox(height: 16),\n\n                    // 闁搞儱褰炵欢顧                    Row(\n                      children: [\n                        Row(\n                          children: [\n                            Container(\n                                width: 12,\n                                height: 12,\n                                color: Colors.blue,\n                                margin: const EdgeInsets.only(right: 4)),\n                            const Text('濞戞挸顑堝ù?, style: TextStyle(fontSize: 14)),\n                          ],\n                        ),\n                        const SizedBox(width: 24),\n                        Row(\n                          children: [\n                            Container(\n                                width: 12,\n                                height: 12,\n                                color: Colors.green,\n                                margin: const EdgeInsets.only(right: 4)),\n                            const Text('濞戞挸锕ｇ槐?, style: TextStyle(fontSize: 14)),\n                          ],\n                        ),\n                        const Spacer(),\n                        Switch(
                          value: networkProvider.isMonitoringTraffic,
                          onChanged: (value) {
                            networkProvider.toggleTrafficMonitoring(interval: const Duration(seconds: 1));
                          },
                        ),
                        const Text('闁烩晜鍨剁敮?, style: TextStyle(fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // 婵炵繝绶氶崳娲炊閹规劑鈧?(浣跨敤闁煎浜滈悾鐐▕婢跺瞼甯涢柛鎺曟硾濞?
                    SizedBox(
                      height: 200,
                      child: CustomPaint(
                        painter: TrafficChartPainter(
                          downloadData: _downloadHistory,
                          uploadData: _uploadHistory,
                          downloadColor: Colors.blue,
                          uploadColor: Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                                width: 12,
                                height: 12,
                                color: Colors.blue,
                                margin: const EdgeInsets.only(right: 4)),
                            const Text('濞戞挸顑堝ù?, style: TextStyle(fontSize: 14)),
                          ],
                        ),
                        const SizedBox(width: 24),
                        Row(
                          children: [
                            Container(
                                width: 12,
                                height: 12,
                                color: Colors.green,
                                margin: const EdgeInsets.only(right: 4)),
                            const Text('濞戞挸锕ｇ槐?, style: TextStyle(fontSize: 14)),
                          ],
                        ),
                        const Spacer(),
                        Switch(
                          value: networkProvider.isMonitoringTraffic,
                          onChanged: (value) {
                            networkProvider.toggleTrafficMonitoring(interval: const Duration(seconds: 1));
                          },
                        ),
                        const Text('闁烩晜鍨剁敮?, style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
            ),\n\n            const SizedBox(height: 24),

            // 闂侇偄鍊块崢銈夊闯閵娿倓绻嗛柟?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('缂傚啯鍨圭划鍫曟焻閸岀偛甯抽柛?,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    networkProvider.networkInterfaces.isEmpty
                        ? const Center(child: Text('闁哄牜浜濇竟姗€宕氶幍顔剧Ч缂備焦绮撻埀顒€鍊块崢銈夊闯?))
                        : Column(
                            children: networkProvider.networkInterfaces.map((dynamic adapterInfo) {
                              // 浣跨敤try-catch閻庣懓顦崣蹇涘捶閹峰矈鍟忛梻鍌ゅ枛閻﹢骞€?                              String getName() {
                                try { return adapterInfo.name?.toString() ?? '闁哄牜浜為悡?; } catch (_) { return '闁哄牜浜為悡?; }
                              }
                              bool isActive() {
                                try { return adapterInfo.isActive ?? false; } catch (_) { return false; }
                              }
                              String getMacAddress() {
                                try { return adapterInfo.macAddress?.toString() ?? '闁哄牜浜為悡?; } catch (_) { return '闁哄牜浜為悡?; }
                              }
                              String getIPv4Address() {
                                try {
                                  if (adapterInfo.ipv4Addresses != null && adapterInfo.ipv4Addresses.isNotEmpty) {
                                    return adapterInfo.ipv4Addresses.first?.toString() ?? '闁哄牜浜為悡?;
                                  }
                                  return '闁哄牜浜為悡?;
                                } catch (_) { return '闁哄牜浜為悡?; }
                              }
                              String getIPv6Address() {
                                try {
                                  if (adapterInfo.ipv6Addresses != null && adapterInfo.ipv6Addresses.isNotEmpty) {
                                    return adapterInfo.ipv6Addresses.first?.toString() ?? '闁哄牜浜為悡?;
                                  }
                                  return '闁哄牜浜為悡?;
                                } catch (_) { return '闁哄牜浜為悡?; }
                              }
                              String getMTU() {
                                try { return adapterInfo.mtu?.toString() ?? '闁哄牜浜為悡?; } catch (_) { return '闁哄牜浜為悡?; }
                              }
                              String getSpeed() {
                                try {
                                  if (adapterInfo.speedMbps != null && adapterInfo.speedMbps > 0) {
                                    return '${adapterInfo.speedMbps} Mbps';
                                  }
                                  return '闁哄牜浜為悡?;
                                } catch (_) { return '闁哄牜浜為悡?; }
                              }
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(getName(),
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold)),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isActive() ? Colors.green : Colors.grey, // 婵炶尪顕ф慨鈺呭箳閵夈儱缍撻柡鍕⒔閵囨氨绱掗懗顖氼棌
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              isActive() ? '鐎规瓕灏换娑㈠箳? : '闁哄牜浜ｇ换娑㈠箳?,
                                              style: const TextStyle(
                                                  color: Colors.white, fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('MAC闁革附婢樺? ${getMacAddress()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('IPv4闁革附婢樺? ${getIPv4Address()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('IPv6闁革附婢樺? ${getIPv6Address()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('MTU: ${getMTU()}',
                                              style: const TextStyle(fontSize: 14)),
                                          Text('闂侇偆鍠庣€? ${getSpeed()}',
                                              style: const TextStyle(fontSize: 14)),
                                          // 缂傚啯鍨甸崣褎绌遍埄鍐х礀闁革腹鍨積tworkInterfaceInfo缂侇偉顔婇懙鎴﹀嫉椤忓懎绲瑰〒?                                          Text('缂傚啯鍨甸崣? 闁哄牜浜為悡?,
                                              style: const TextStyle(fontSize: 14)),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 閺夆晜绋撻埢鑲╃磾閹寸姷鎹曚娇鐢?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('閺夆晜绋撻埢鑲╃磾閹寸姷鎹曚娇鐢?,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    // 闁哄嫬澧介妵姘交濞戞埃鏌ょ紓鍐╁灩缁埖娼婚悙鏉戝濞ｅ洠鍓濇导?                    networkProvider.networkConnections.isEmpty
                        ? const Center(child: Text('闁哄棗鍊瑰Λ銈吤虹拠鎻捫楅弶鈺冨仦鐢?))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: networkProvider.networkConnections.length,
                            itemBuilder: (context, index) {
                              final connection = networkProvider.networkConnections[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue.shade100,
                                  child: Text(
                                      connection.processName.isNotEmpty
                                        ? connection.processName.substring(0, 2).toUpperCase()
                                        : '??',
                                      style: const TextStyle(color: Colors.blue)),
                                ),
                                title: Text(connection.processName.isNotEmpty 
                                    ? connection.processName 
                                    : '闁哄牜浜為悡鈩冩交濞戞埃鏌?),
                                subtitle: Text('${connection.localAddress}:${connection.localPort} 闁?${connection.remoteAddress}:${connection.remotePort}'),
                                trailing: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(connection.protocol),
                                    Text(connection.state,
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // DNS闁哄牆绉存慨鐔煎闯閵娿倓绻嗛柟?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DNS闁哄牆绉存慨鐔煎闯?,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    networkProvider.dnsServers.isEmpty
                        ? const Center(child: Text('闁哄牜浜濇竟姗€宕氶惂濉廠闁哄牆绉存慨鐔煎闯閵娿倓绻嗛柟?))
                        : Column(
                            children: networkProvider.dnsServers.map((dns) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.dns, color: Colors.blue),
                                    const SizedBox(width: 12),
                                    Text(dns),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ],
                ),
              ),
            ),\n          ],\n        ),\n      ),\n    );\n      },\n    );\n  }\n\n  Widget _buildSpeedMetric(String label, String value, Color color) {\n    return Column(\n      children: [\n        Text(\n          label,\n          style: const TextStyle(fontSize: 14, color: Colors.grey),\n        ),\n        const SizedBox(height: 4),\n        Text(\n          value,\n          style: TextStyle(\n              fontSize: 16, fontWeight: FontWeight.bold, color: color),\n        ),\n      ],\n    );\n  }\n}\n\n// 婵炲鍔嶉崜浼存晬濮濅骏tworkStatus缂侇偉顕у﹢鐙絜tworkMonitorProvider濞戞搩鍘奸崙锛勭磼韫囨挾鏆板☉鏂款檧缁辨繃娼诲▎鎾虫濞戞挸绉撮崯鈧梺鎻掔Т椤﹁尙鈧鐭粻鐒卬\nclass NetworkTrafficPoint {\n  final DateTime timestamp;\n  final int value; // 閻庢稒顨夋俊?缂佸濡皀\n  NetworkTrafficPoint(this.timestamp, this.value);\n}\n\nclass ActiveConnection {\n  final String localAddress;\n  final int localPort;\n  final String remoteAddress;\n  final int remotePort;\n  final String protocol;\n  final String state;\n  final String processName;\n\n  ActiveConnection(\n    this.localAddress,\n    this.localPort,\n    this.remoteAddress,\n    this.remotePort,\n    this.protocol,\n    this.state,\n    this.processName,\n  );\n}\n\nclass ProcessNetworkUsage {\n  final String name;\n  final String description;\n  final double totalDownload; // MB\n  final double totalUpload; // MB\n  final int currentDownload; // B/s\n  final int currentUpload; // B/s\n\n  ProcessNetworkUsage(\n    this.name,\n    this.description,\n    this.totalDownload,\n    this.totalUpload,\n    this.currentDownload,\n    this.currentUpload,\n  );\n}\n\nclass NetworkAdapter {\n  final String name;\n  final String macAddress;\n  final String ipv4Address;\n  final String ipv6Address;\n  final String subnetMask;\n  final String gateway;\n  final List<String> dnsServers;\n  final bool isConnected;\n  final int speed; // Mbps\n\n  NetworkAdapter({\n    required this.name,\n    required this.macAddress,\n    required this.ipv4Address,\n    required this.ipv6Address,\n    required this.subnetMask,\n    required this.gateway,\n    required this.dnsServers,\n    required this.isConnected,\n    required this.speed,\n  });\n}\n\nclass TrafficChartPainter extends CustomPainter {\n  final List<NetworkTrafficPoint> downloadData;\n  final List<NetworkTrafficPoint> uploadData;\n  final Color downloadColor;\n  final Color uploadColor;\n\n  TrafficChartPainter({\n    required this.downloadData,\n    required this.uploadData,\n    required this.downloadColor,\n    required this.uploadColor,\n  });\n\n  @override\n  void paint(Canvas canvas, Size size) {\n    // 缂備焦锚閸╂鎳楃仦鐐彲缂傚啯鍨堕悧绔唍    _drawGrid(canvas, size);\n\n    // 濡偓濞村鍎插Σ鎼佸触閿旇姤绠掓暟鎹甛n    final hasData = downloadData.isNotEmpty && uploadData.isNotEmpty;\n    if (!hasData) {\n      // 濠碘€冲€归悘澶嬬梾閺堝鏆熼幑顕€鏁嶅畝鈧划顖炲礆閼搁潧绲圭紒鈧悜妯荤€柡鍫㈡偟n      final textPainter = TextPainter(\n        text: const TextSpan(\n          text: '闁哄棗鍊瑰Λ銈吤规笟鈧崳鐑樻殶閹?,\n          style: TextStyle(color: Colors.grey, fontSize: 16),\n        ),\n        textAlign: TextAlign.center,\n        textDirection: TextDirection.ltr,\n      );\n      textPainter.layout(minWidth: size.width);\n      textPainter.paint(\n        canvas,\n        Offset(\n          (size.width - textPainter.width) / 2,\n          (size.height - textPainter.height) / 2,\n        ),\n      );\n      return;\n    }\n\n    // 闁瑰灚鍎抽崺宀勫嫉閳ь剚寰勮閳ь剛鍞眓    final values = <int>[];\n    if (downloadData.isNotEmpty) {\n      values.addAll(downloadData.map((p) => p.value));\n    }\n    if (uploadData.isNotEmpty) {\n      values.addAll(uploadData.map((p) => p.value));\n    }\n    final maxValue = values.reduce((a, b) => a > b ? a : b);\n\n    // 缂備焦锚閸╂绋夌€ｎ厽绁伴柡鍥皺閸ゅ毒n    if (downloadData.isNotEmpty) {\n      _drawLine(canvas, size, downloadData, maxValue,\n          downloadColor.withAlpha((0.8 * 255).round()));\n    }\n\n    // 缂備焦锚閸╂绋夋繝浣虹倞闁哄洩灏欓崵宥緉    if (uploadData.isNotEmpty) {\n      _drawLine(canvas, size, uploadData, maxValue,\n          uploadColor.withAlpha((0.8 * 255).round()));\n    }\n  }\n\n  void _drawGrid(Canvas canvas, Size size) {\n    final gridPaint = Paint()\n      ..color = Colors.grey.shade300\n      ..strokeWidth = 0.5;\n\n    // 婵ɑ娼欓柦鈺冪磾閹寸偟澹愮紒鍓х瑲n    for (int i = 0; i <= 4; i++) {\n      final y = size.height * 0.1 + (size.height * 0.8 * i / 4);\n      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);\n    }\n\n    // 闁搞劌鍊诲ú璺ㄧ磾閹寸偟澹愮紒鍓х瑲n    for (int i = 0; i <= 5; i++) {\n      final x = size.width * i / 5;\n      canvas.drawLine(\n          Offset(x, size.height * 0.1), Offset(x, size.height), gridPaint);\n    }\n  }\n\n  void _drawLine(Canvas canvas, Size size, List<NetworkTrafficPoint> data,\n      int maxValue, Color color) {\n    if (data.isEmpty) return;\n\n    final paint = Paint()\n      ..color = color\n      ..strokeWidth = 2\n      ..style = PaintingStyle.stroke;\n\n    final path = Path();\n    for (int i = 0; i < data.length; i++) {\n      final x = i * (size.width / (data.length - 1));\n      // 婵烇綀顕ф慨鐐哄嫉閳ь剛浜歌箛鎾亾绾绀夐梺顒€鐏濋崢銈夊箥閳ь剟寮垫径灞戒化闂侇喛妫勫﹢顏呮償閺囥垹鍔n      final minValue = maxValue * 0.1;\n      final effectiveMax = maxValue > minValue ? maxValue : minValue;\n      final y = size.height -\n          (data[i].value / effectiveMax * size.height * 0.8 +\n              size.height * 0.1);\n\n      if (i == 0) {\n        path.moveTo(x, y);\n      } else {\n        path.lineTo(x, y);\n      }\n    }\n\n    canvas.drawPath(path, paint);\n  }\n\n  @override\n  bool shouldRepaint(covariant CustomPainter oldDelegate) {\n    return true;\n  }\n}\n\n

