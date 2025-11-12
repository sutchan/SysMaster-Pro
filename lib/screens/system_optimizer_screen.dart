import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../modules/log_manager.dart' as log;
import '../../providers/system_optimizer_provider.dart';

class SystemOptimizerScreen extends StatefulWidget {
  const SystemOptimizerScreen({super.key});

  @override
  State<SystemOptimizerScreen> createState() => _SystemOptimizerScreenState();
}

class _SystemOptimizerScreenState extends State<SystemOptimizerScreen> {
  // 闁绘鍩栭埀?  bool _isScanning = false;
  bool _isOptimizing = false;
  double _progress = 0.0;
  String _statusMessage = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _initializeData() async {
    try {
      // 娴犲窋rovider閸旂姾娴囬崚婵嗩潗鏁版嵁
      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      await provider.initialize();
    } catch (e) {
      log.LogManager.logError('閸掓繂顫愰崠鏍兇缂佺喍绱崠鏍ф珤鏁版嵁闁挎瑨顕? $e', 'SystemOptimizerScreen');
      setState(() {
        _errorMessage = '鏁版嵁閸旂姾娴囬柨娆掝嚖閿涘矁顕娴嬨儳閮寸紒鐔告綀闂?;
      });
    }
  }

  Future<void> _startFullOptimization() async {
    if (_isOptimizing) return;

    // 閸掓稑缂撻張顒€婀碿ontext瀵洜鏁?    final buildContext = context;

    setState(() {
      _isOptimizing = true;
      _progress = 0.0;
      _statusMessage = '鐎殿喒鍋撳┑顔碱儑闁绱掗悢鍓佸枠闁?..';
      _errorMessage = null;
    });

    try {
      // 閼惧嘲褰噋rovider娑擃厾娈戞稉顓㈡？娴兼ê瀵叉い鐢告桨      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      final selectedItems = provider.state.optimizationItems
          .where((item) => item.isSelected)
          .toList();

      if (selectedItems.isEmpty) {
        if (buildContext.mounted) {
          ScaffoldMessenger.of(buildContext).showSnackBar(
            const SnackBar(content: Text('閻犲洨鏌夐崵锔句焊閹达腹鍋撴径瀣仴濞戞挴鍋撳銈夆偓娑氬枠闁告牗鐗楅幖閿嬫媴?)),
          );
        }
        setState(() {
          _isOptimizing = false;
          _statusMessage = '鍙栨秷娴兼ê瀵?;
        });
        return;
      }

      // 闁俺绻僷rovider閹笛嗩攽娴兼ê瀵查幙宥勭稊
      await provider.runOptimization(
        selectedItems,
        onProgress: (progress, message) {
          setState(() {
            _progress = progress;
            _statusMessage = message;
          });
        },
      );

      // 鐎瑰本鍨氭导妯哄
      setState(() {
        _isOptimizing = false;
        _progress = 1.0;
        _statusMessage = '娴兼ê瀵茬€瑰本鍨?;
      });

      // 妫€娴嬵櫓ontext鏄惁娓氭繄鍔ч張澶嬫櫏
      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          const SnackBar(content: Text('缁崵绮烘导妯哄鐎瑰本鍨氶敍?)),
        );
      }
    } catch (e) {
      log.LogManager.logError('缁崵绮烘导妯哄鏉╁洨鈻兼稉顓炲毉闁? $e', 'SystemOptimizerScreen');

      setState(() {
        _isOptimizing = false;
        _statusMessage = '濞村吋锚鐎垫煡宕欏ú顏呮櫓';
        _errorMessage = '娴兼ê瀵叉潻鍥┾柤娑擃厼鍤柨? $e';
      });

      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          SnackBar(content: Text('娴兼ê瀵叉潻鍥┾柤娑擃厼鍤柨? $e')),
        );
      }
    }
  }

  Future<void> _scanJunkFiles() async {
    if (_isScanning) return;

    // 閸掓稑缂撻張顒€婀碿ontext瀵洜鏁?    final buildContext = context;

    setState(() {
      _isScanning = true;
      _progress = 0.0;
      _statusMessage = '瀵偓婵澹傞幓蹇撶€崷鐐瀮娴?..';
      _errorMessage = null;
    });

    try {
      // 闁俺绻僷rovider閹笛嗩攽閸ㄥ啫婧囨枃浠堕幍顐ｅ伎
      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      await provider.scanJunkFiles(
        onProgress: (progress, message) {
          setState(() {
            _progress = progress;
            _statusMessage = message;
          });
        },
      );

      setState(() {
        _isScanning = false;
        _statusMessage = '閹殿偅寮跨€瑰本鍨?;
      });

      // 妫€娴嬵櫓ontext鏄惁娓氭繄鍔ч張澶嬫櫏
      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          const SnackBar(content: Text('閸ㄥ啫婧囨枃浠堕幍顐ｅ伎鐎瑰本鍨氶敍?)),
        );
      }
    } catch (e) {
      log.LogManager.logError('閹殿偅寮块崹鍐ㄦ簢鏂囦欢閺冭泛鍤柨? $e', 'SystemOptimizerScreen');
      setState(() {
        _isScanning = false;
        _statusMessage = '闁规鍋呭鍧楀礄濞差亝鏅?;
        _errorMessage = '閹殿偅寮挎潻鍥┾柤娑擃厼鍤柨? $e';
      });

      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          SnackBar(content: Text('閹殿偅寮挎潻鍥┾柤娑擃厼鍤柨? $e')),
        );
      }
    }
  }

  Future<void> _cleanJunkFiles() async {
    // 閺勫墽銇氱涵顔款吇鐎电鐦藉?   final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('娓呯悊闁搞劌鍟┃鍥ㄦ瀮娴?),
            content: const Text('绾喖鐣剧憰浣圭閻炲棙澧嶉張澶愨偓澶夎厬閻ㄥ嫬鐎崷鐐瀮娴犺泛鎮ч敍鐔割劃閹垮秳缍旀稉宥呭讲閹垹顦查妴?)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('鍙栨秷'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('绾喖鐣?, style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      // 浣跨敤Future.microtask绾喕绻氶崷銊︻劀绾喚娈戦弮鑸垫簚閺囧瓨鏌奤I閸滃本澧界悰灞界磽濮濄儲鎼锋担?     Future.microtask(() async {
        if (!mounted) return;
        
        // 閸︺劌绱撳銉ゆ崲閸斺€茶厬閼惧嘲褰噋rovider鐎圭偘绶?        final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
        
        setState(() {
          _isOptimizing = true;
          _progress = 0.0;
          _statusMessage = '瀵偓婵绔婚悶鍡楃€崷鐐瀮娴?..';
          _errorMessage = null;
        });
        
        try {
          await provider.cleanJunkFiles(
            onProgress: (progress, message) {
              if (mounted) {
                setState(() {
                  _progress = progress;
                  _statusMessage = message;
                });
              }
            },
          );

          if (mounted) {
            setState(() {
              _statusMessage = '娓呯悊鐎瑰本鍨?;
            });

            log.LogManager.logInfo('閸ㄥ啫婧囨枃浠舵竻鐞嗘垚鍔?, 'SystemOptimizerScreen');
            
            // 浣跨敤WidgetsBinding绾喕绻氶崷鈺瀠ild閸氬氦鐨熼悽?           WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('閸ㄥ啫婧囨枃浠舵竻鐞嗙€瑰本鍨氶敍?)),
                );
              }
            });
          }
        } catch (e) {
          log.LogManager.logError('娓呯悊閸ㄥ啫婧囨枃浠堕弮璺哄毉闁? $e', 'SystemOptimizerScreen');
          if (mounted) {
            setState(() {
              _statusMessage = '娓呯悊闁告垶妞介弫?;
              _errorMessage = '娓呯悊鏉╁洨鈻兼稉顓炲毉闁? $e';
            });
            
            // 浣跨敤WidgetsBinding绾喕绻氶崷鈺瀠ild閸氬氦鐨熼悽?           WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('娓呯悊鏉╁洨鈻兼稉顓炲毉闁? $e')),
                );
              }
            });
          }
        } finally {
          if (mounted) {
            setState(() {
              _isOptimizing = false;
            });
          }
        }
      });
      return; // 闁圭粯鍔曟晶鐘虫交閺傛寧绀€闁挎稑鑻ú婊勭▔閸濆嫮鏉介梻鍕噹娴兼劖鎷呭鍐ㄥ殥缂備礁绻愬﹢顏勵嚗椤旂粯宕查柛鏂衡偓鑼跺幀濠㈣泛瀚幃濠冪?    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    // 娴犲窋rovider閼惧嘲褰囨暟鎹?    final optimizerData = Provider.of<SystemOptimizerProvider>(context).state;
    final isLoading = optimizerData.isLoading;
    final hasError = optimizerData.error != null;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 闁挎瑨顕ら幓鎰仛
            if (_errorMessage != null || hasError)
              Card(
                elevation: 4,
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('闁挎瑨顕?, style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold,
                          color: Colors.red)),
                      const SizedBox(height: 8),
                      Text(_errorMessage ?? optimizerData.error ?? '閺堫亞鐓￠柨娆掝嚖')
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _initializeData,
                        child: const Text('闂佹彃绉烽惁?),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 闁告梻濮惧ù鍥箵閹邦喓浠?            if (isLoading && _errorMessage == null)
              const Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        const Text('濮濓絽婀崝鐘烘祰鏁版嵁...')
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 韫囶偊鈧喍绱崠鏍у隘閸?           Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('韫囶偊鈧喍绱崠?,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 濞村吋锚鐎靛弶銇勮ぐ鎺嗗亾婢跺顏?                    for (var item in optimizerData.optimizationItems)
                      CheckboxListTile(
                        title: Text(item.title),
                        subtitle: Text(item.description),
                        value: item.isSelected,
                        onChanged: (value) {
                  // 闁俺绻僷rovider閺囧瓨鏌婇柅澶夎厬閻樿埖鈧?                 final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
                  provider.toggleOptimizationItem(item.title, value ?? false);
                },
                        secondary: Icon(item.icon),
                      ),

                    // 濞村吋锚鐎垫煡骞愭径鎰唉
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('娑撯偓闁款喕绱崠?),
                        onPressed: _startFullOptimization,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 杩涘害閸滃瞼濮搁幀?           if (_isScanning || _isOptimizing)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(value: _progress),
                      const SizedBox(height: 16),
                      Text(_statusMessage,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.cancel),
                        label: const Text('鍙栨秷娴兼ê瀵?),
                        onPressed: () async {
                          // 鐠嬪啰鏁rovider閻ㄥ嫬褰囧☉鍫熸煙濞?                         final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
                          provider.cancelOptimization();
                          
                          // 闁哄洤鐡ㄩ弻濂闁绘鍩栭埀?                          setState(() {
                            _isScanning = false;
                            _isOptimizing = false;
                            _statusMessage = '閹垮秳缍斿鎻掑絿濞?;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
                          provider.cancelOptimization();
                          setState(() {
                            _isScanning = false;
                            _isOptimizing = false;
                            _statusMessage = '閹垮秳缍斿鎻掑絿濞?;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: const Text(
                          '鍙栨秷娴兼ê瀵?,
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // 闁搞劌鍟┃鍥ㄦ瀮娴犺埖绔婚悶?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('閸ㄥ啫婧囨枃浠舵竻鐞?,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.search),
                          label: const Text('閹殿偅寮?)},{"old_str":"                    // 闁搞劌鍟┃鍥ㄦ瀮娴犲爼宕氬Δ鍕┾偓?,"new_str":"                    // 閸ㄥ啫婧囨枃浠堕崚妤勩€?},{
                          onPressed: (!_isScanning && !_isOptimizing) ? _scanJunkFiles : null,
                        )
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 闁搞劌鍟┃鍥ㄦ瀮娴犲爼宕氬Δ鍕┾偓?                    optimizerData.junkFiles.isEmpty && !_isScanning
                        ? const Center(child: Text('鐠囬鍋ｉ崙缁樺閹诲繑瀵滈柦顔芥偝缁便垹鐎崷鐐瀮娴?))
                        : Column(
                            children: [
                              for (var fileInfo in optimizerData.junkFiles)
                                Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(fileInfo.type,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            Text(fileInfo.path,
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey)),
                                          ],
                                        ),
                                        Text(_formatBytes(fileInfo.size)),
                                      ],
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('娓呯悊闁鑵戦惃鍕€崷鐐瀮娴?)},{"old_str":"                    // 闁告凹鍨版慨鈺傘亜閸︻収鍚€闁?","new_str":"                    // 閸氼垰濮╂い鍦吀閻?},{"old_str":
                                onPressed: optimizerData.junkFiles.isNotEmpty ? _cleanJunkFiles : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 闁告凹鍨版慨鈺傘亜閸︻収鍚€闁?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('闁告凹鍨版慨鈺傘亜閸︻収鍚€闁?,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 闁告凹鍨版慨鈺傘亜閻熸澘鐏欓悶?                    optimizerData.startupApps.isEmpty
                        ? const Center(child: Text('閺堫亝澹橀崚鏉挎儙閸斻劑銆?))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: optimizerData.startupApps.length,
                            itemBuilder: (context, index) {
                              final app = optimizerData.startupApps[index];
                              return ListTile(
                                leading: const Icon(Icons.launch_outlined),
                                title: Text(app.name),
                                subtitle: Text('${app.executable} 鐠?${app.source}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(app.priority,
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey)),
                                    const SizedBox(width: 16),
                                    Switch(
                                      value: app.isEnabled,
                                      onChanged: (value) async {
                                        // 閸掓稑缂撻張顒€婀碿ontext瀵洜鏁?                                        final localContext = context;

                                        try {
                                          // 闁俺绻僷rovider娣囶喗鏁奸崥顖氬З妞ゅ湱濮搁幀?                                         final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                          await provider.toggleStartupApp(app.name, value);

                                          log.LogManager.logInfo(
                                              '閸氼垰濮╂い?{app.name}瀹?{value ? '鍚敤' : '缁備胶鏁?}'},{"old_str":"                            // 浣跨敤WidgetsBinding缁绢収鍠曠换姘跺捶閳虹€爄ld闁告艾姘﹂惃鐔兼偨?","new_str":"                            // 浣跨敤WidgetsBinding绾喕绻氶崷鈺瀠ild閸氬氦鐨熼悽?},{"old_str":
                                              'SystemOptimizerScreen');

                                          // 浣跨敤WidgetsBinding缁绢収鍠曠换姘跺捶閳虹€爄ld闁告艾姘﹂惃鐔兼偨?                                          if (localContext.mounted) {
                                            WidgetsBinding.instance.addPostFrameCallback((_) {
                                              ScaffoldMessenger.of(localContext)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        '闁告凹鍨版慨鈺傘亜?{app.name}鐎?{value ? '鍚敤' : '缂佸倷鑳堕弫?}')),
                                              );
                                            });
                                          }
                                        } catch (e) {
                                          log.LogManager.logError(
                                              '濞ｅ浂鍠楅弫濂稿触椤栨艾袟濡?{app.name}闁哄啳娉涢崵顓㈡煥? $e',
                                              'SystemOptimizerScreen');

                                          // 浣跨敤WidgetsBinding缁绢収鍠曠换姘跺捶閳虹€爄ld闁告艾姘﹂惃鐔兼偨?                                          if (localContext.mounted) {
                                            WidgetsBinding.instance.addPostFrameCallback((_) {
                                              ScaffoldMessenger.of(localContext)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content:
                                                        Text('濞ｅ浂鍠楅弫濂稿触椤栨艾袟濡炪倗鎳撻妵鎴犳嫻閵夘垳绀夐悹鍥腹娴滄帞绮婚敍鍕€為柛娑欘焾闂娾晜绂掗崐鐔虹閻?)),
                                              );
                                            });
                                          }
                                        }
                                      },
                                    ),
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

            // 閺堝秴濮熺粻锛勬倞
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('閺堝秴濮熺粻锛勬倞',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 閺堝秴濮熼崚妤勩€?                    optimizerData.services.isEmpty
                        ? const Center(child: Text('閺堫亝澹橀崚鎵兇缂佺喐婀囬崝?))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: optimizerData.services.length,
                            itemBuilder: (context, index) {
                              final service = optimizerData.services[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(service.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: service.status == 'Running'
                                                  ? Colors.green
                                                  : Colors.grey,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              service.status,
                                              style: const TextStyle(
                                                  color: Colors.white, fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(service.displayName,
                                          style: const TextStyle(
                                              fontSize: 12, color: Colors.grey)),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('閸氼垰濮╃猾璇茬€? ${service.startupType}')},{"old_str":"                                            // 闁告帗绋戠紓鎾诲嫉椤掆偓濠€纰縪ntext鐎殿喗娲滈弫?,"new_str":"                                            // 閸掓稑缂撻張顒€婀碿ontext瀵洜鏁?},{"old_str":"                                            // 闂侇偅淇虹换鍍穜ovider濞ｅ浂鍠楅弫濂稿嫉瀹ュ懎顫ら柛姘煎灠婵晝鐚剧拠鑼偓?,"new_str":"                                            // 闁俺绻僷rovider娣囶喗鏁奸張宥呭閸氼垰濮╃猾璇茬€?},{"old_str":
                                          Switch(
                                            value: service.isAutoStart,
                                            onChanged: (value) async {
                                              // 闁告帗绋戠紓鎾诲嫉椤掆偓濠€纰縪ntext鐎殿喗娲滈弫?                                              final localContext = context;

                                              try {
                                                // 闂侇偅淇虹换鍍穜ovider濞ｅ浂鍠楅弫濂稿嫉瀹ュ懎顫ら柛姘煎灠婵晝鐚剧拠鑼偓?                                                final provider = Provider.of<SystemOptimizerProvider>(localContext, listen: false);
                                                await provider.toggleServiceAutoStart(service.displayName, value);

                                                log.LogManager.logInfo(
                                                    '闁哄牆绉存慨?{service.name}闁告凹鍨版慨鈺冪尵鐠囪尙鈧嘲顔忛崣澶嬬函闁?,
                                                    'SystemOptimizerScreen');

                                                if (localContext.mounted) {
                                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                                    ScaffoldMessenger.of(localContext)
                                                        .showSnackBar(
                                                      SnackBar(
                                                          content: Text(
                                                              '闁哄牆绉存慨?{service.name}闁告凹鍨版慨鈺冪尵鐠囪尙鈧嘲顔忛崣澶嬬函闁?)),
                                                    );
                                                  });
                                                }
                                              } catch (e) {
                                                log.LogManager.logError(
                                                    '濞ｅ浂鍠楅弫濂稿嫉瀹ュ懎顫?{service.name}闁哄啳娉涢崵顓㈡煥? $e',
                                                    'SystemOptimizerScreen');

                                                if (localContext.mounted) {
                                                  ScaffoldMessenger.of(localContext)
                                                      .showSnackBar(
                                                    SnackBar(
                                                        content:
                                                            Text('娣囶喗鏁奸張宥呭闁挎瑨顕ら敍宀冾嚞娴犮儳顓搁悶鍡楁喅闊偂鍞ゆ潻鎰攽')
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// 閺夊牆鎳庢慨顏嗙尵?class OptimizationItem {
  final String title;
  final String description;
  bool isSelected;
  final IconData icon;

  OptimizationItem(this.title, this.description, this.isSelected, this.icon);
}

class StartupApp {
  final String name;
  final String executable;
  bool isEnabled;
  final String priority;
  final String source;

  StartupApp(
      this.name, this.executable, this.isEnabled, this.priority, this.source);
}

class ServiceInfo {
  final String name;
  final String displayName;
  final String status;
  String startupType;
  bool isAutoStart;

  ServiceInfo(this.name, this.displayName, this.status, this.startupType,
      this.isAutoStart);
}

class JunkFileInfo {
  final String type;
  final String path;
  final int size; // 閻庢稒顨夋俊?
  JunkFileInfo(this.type, this.path, this.size);
}
\n\n

