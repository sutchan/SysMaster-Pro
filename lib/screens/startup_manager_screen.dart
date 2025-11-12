import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modules/log_manager.dart' as log;
import '../providers/system_optimizer_provider.dart';
import '../utils/system_optimizer_util.dart';

class StartupManagerScreen extends StatefulWidget {
  const StartupManagerScreen({super.key});

  @override
  State<StartupManagerScreen> createState() => _StartupManagerScreenState();
}

class _StartupManagerScreenState extends State<StartupManagerScreen> {
  bool _isLoading = false;
  bool _isOptimizing = false;
  double _progress = 0.0;
  String _statusMessage = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStartupItems();
  }

  // 闁告梻濮惧ù鍥触椤栨艾袟濡炪倛顫夐弳鐔煎箲?  Future<void> _loadStartupItems() async {
    // 閸︺劌绱撳銉︽惙娴ｆ粌绱戞慨瀣閼惧嘲褰嘝rovider鐎圭偘绶ラ敍宀勪缉閸忓秴鍨垫慨瀣閺堢喖妫夸娇鐢╟ontext
    final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
    
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // 浣跨敤妫板嫬鍘涢懢宄板絿閻ㄥ埦rovider鐎圭偘绶?      if (provider.state.startupApps.isEmpty) {
        await provider.initialize();
      }

      // 閼惧嘲褰囬崢鐔奉潗閸氼垰濮╂い瑙勬殶閹? 浣跨敤閸楁洑绶ラ弬鐟扮础
      await SystemOptimizerUtil.instance.getStartupItems();

    } catch (e) {
      log.LogManager.logError('闁告梻濮惧ù鍥触椤栨艾袟濡炪倗鎳撻妵鎴犳嫻? $e', 'StartupManagerScreen');
      setState(() {
        _errorMessage = '闁告梻濮惧ù鍥触椤栨艾袟濡炪倗鎳撻妵鎴犳嫻閵夘垳绀夐悹鍥敱椤ュ懘寮婚妷褔鍏囩紓浣哄枑濞煎牓姊?;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 闁告帒娲﹀畷鏌ュ触椤栨艾袟濡炪倕婀辨慨鎼佸箑?  Future<void> _toggleStartupApp(StartupApp app, bool isEnabled) async {
    try {
      // 闂侇偅淇虹换鍍穜ovider濞ｅ浂鍠楅弫濂告偐閼哥鍋?      final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
      await provider.toggleStartupApp(app.name, isEnabled);

      log.LogManager.logInfo('闁告凹鍨版慨鈺傘亜?{app.name}鐎?{isEnabled ? '鍚敤' : '缂佸倷鑳堕弫?}', 'StartupManagerScreen');

      // 闁哄嫬澧介妵姘灇閸旂喎鈽夐崼鐔剁礀
      if (mounted) {
        // 闁革腹鏆昽unted濡偓濞村鍎遍崬瀵糕偓鐟邦槸閸欏繘宕锋０浣糕枏闁烩懇鏆塷ntext
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('闁告凹鍨版慨鈺傘亜?{app.name}鐎?{isEnabled ? '鍚敤' : '缂佸倷鑳堕弫?}')),
        );
      }
    } catch (e) {
      log.LogManager.logError('濞ｅ浂鍠楅弫濂稿触椤栨艾袟濡?{app.name}闁哄啳娉涢崵顓㈡煥? $e', 'StartupManagerScreen');

      if (mounted) {
        // 闁革腹鏆昽unted濡偓濞村鍎遍崬瀵糕偓鐟邦槸閸欏繘宕锋０浣糕枏闁烩懇鏆塷ntext
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('濞ｅ浂鍠楅弫濂稿触椤栨艾袟濡炪倗鎳撻妵鎴犳嫻閵夘垳绀夐悹鍥腹娴滄帞绮婚敍鍕€為柛娑欘焾闂娾晜绂掗崐鐔虹閻?)),
        );
      }
    }
  }

  // 濞戞挴鍋撻梺娆惧枙缁鳖參宕犻弽褎鍎欓柛鏂诲姂閵?  Future<void> _optimizeAllStartupApps() async {
    // 闁稿繐鐗愰獮蹇涘矗閺堢垘ovider閻庡湱鍋樼欢銉╂晬瀹€鍕級闁稿繐绉村﹢顏勵嚕閸屾侗鍔勯柟鍨С缂嶆梹绋夐婵嗏枏闁烩懇鏆塷ntext
    final provider = Provider.of<SystemOptimizerProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('濞村吋锚鐎垫煡宕ラ姘楀?),
            content: const Text('绾喖鐣剧憰浣风喘閸栨牗澧嶉張澶婃儙閸斻劑銆嶉崥妤嬬吹鏉╂瑥鐨㈢粋浣烘暏閸欘垵鍏樿ぐ鍗炴惙缁崵绮洪幀褑鍏橀惃鍕瑝韫囧懓顩﹂崥顖氬З妞ゅ箍鈧?),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('鍙栨秷'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('绾喖鐣?),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      setState(() {
        _isOptimizing = true;
        _progress = 0.0;
        _statusMessage = '鐎殿喒鍋撳┑顔碱儎缁鳖參宕犻弽褎鍎欓柛鏂诲姂閵?..';
      });

      final startupApps = provider.state.startupApps;

      // 闁圭瑳鍡╂斀濞村吋锚鐎?      for (int i = 0; i < startupApps.length; i++) {
        final app = startupApps[i];
        
        // 閻犲洤妫楅崺鍡涘矗椤栨繂鍘村☉鎾崇Ч濞撳墎鎲版担鐑樼暠闁告凹鍨版慨鈺傘亜閻у摜绀勯梺顐ｈ壘閻栧爼寮伴娆戭伇濞存粍绋掑ú鍧楀棘閺夋寧鐝ら柕鍡曠婵亪骞嶇€ｎ剛鎼奸柨?        if (app.name.toLowerCase().contains('updater') ||
            app.name.toLowerCase().contains('helper') ||
            app.name.toLowerCase().contains('notification') ||
            app.name.toLowerCase().contains('scheduler')) {
          await _toggleStartupApp(app, false);
        }
        
        setState(() {
          _progress = (i + 1) / startupApps.length;
          _statusMessage = '鐎规瓕寮撶槐顓㈠礌?${i + 1}/${startupApps.length} 濞戞搩浜滈幆搴ㄥ礉閵娾斂鈧?;
        });
        
        await Future.delayed(const Duration(milliseconds: 200));
        if (!mounted) return;
      }

      setState(() {
        _statusMessage = '闁告凹鍨版慨鈺傘亜闁稓鍠橀柛鏍ㄧ墪閻ｎ剟骞?;
      });

      if (mounted) {
        // 闁革腹鏆昽unted濡偓濞村鍎遍崬瀵糕偓鐟邦槸閸欏繘宕锋０浣糕枏闁烩懇鏆塷ntext
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('闁告凹鍨版慨鈺傘亜闁稓鍠橀柛鏍ㄧ墪閻ｎ剟骞嬮幇鍓佺＜')),
        );
      }

    } catch (e) {
      log.LogManager.logError('濞村吋锚鐎垫煡宕ラ姘楀銈堫潐濡炲倿宕欏ú顏呮櫓: $e', 'StartupManagerScreen');
      setState(() {
        _statusMessage = '濞村吋锚鐎垫煡鏁婄拠?;
        _errorMessage = '濞村吋锚鐎靛弶娼婚崶鈹炬煠濞戞搩鍘奸崵顓㈡煥? $e';
      });

      if (mounted) {
        // 闁革腹鏆昽unted濡偓濞村鍎遍崬瀵糕偓鐟邦槸閸欏繘宕锋０浣糕枏闁烩懇鏆塷ntext
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('濞村吋锚鐎靛弶娼婚崶鈹炬煠濞戞搩鍘奸崵顓㈡煥? $e')),
        );
      }
    } finally {
      setState(() {
        _isOptimizing = false;
      });
    }
  }

  // 閼惧嘲褰囬崥顖氬З妞ゅ綊顥撻梽鈺勭槑缁? String _getRiskLevel(StartupApp app) {
    if (app.name.toLowerCase().contains('microsoft') ||
        app.name.toLowerCase().contains('windows')) {
      return '濞达絽閰ｉˉ鎾绘⒔?;
    } else if (app.name.toLowerCase().contains('updater') ||
               app.name.toLowerCase().contains('helper')) {
      return '濞戞搩鍙冮ˉ鎾绘⒔?;
    } else if (app.priority == 'High') {
      return '濞戞搩鍙冮悵顔筋槹鎼淬劍鐝?;
    } else {
      return '濞达絽閰ｉˉ鎾绘⒔?;
    }
  }

  // 閼惧嘲褰囨搴ㄦ珦鐠囧嫮楠囩€电懓绨查惃鍕杹閼? Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case '濞达絽閰ｉˉ鎾绘⒔?:
        return Colors.green;
      case '濞戞搩鍙冮ˉ鎾绘⒔?:
        return Colors.yellow.shade600;
      case '濞戞搩鍙冮悵顔筋槹鎼淬劍鐝?:
        return Colors.orange;
      case '濡ゅ倹锕㈤ˉ鎾绘⒔?:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // 闁告凹鍨版慨鈺傘亜绾拋鍤婇柟顖氭噹椤曨喚鎷犲┑鍥舵敱
  void _showStartupAppDetails(StartupApp app) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(app.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('闁告瑯鍨辨晶鐣屾偘鐏炵偓鐎ù?', app.executable),
              _buildDetailRow('闁绘鍩栭埀?', app.isEnabled ? '鐎瑰憡褰冮幆搴ㄦ偨? : '鐎规瓕灏欓々锕傛偨?),
              _buildDetailRow('濞村吋锚閸樻稓鐥?', app.priority),
              _buildDetailRow('闁哄鍎茬花?', app.source),
              _buildDetailRow('濡炲閰ｅ▍鎾舵嫚閸曨亜寮?', _getRiskLevel(app)),
              _buildDetailRow(
                '鐎点倝缂氶?', 
                app.isEnabled && (_getRiskLevel(app) != '濞达絽閰ｉˉ鎾绘⒔?)
                    ? '鐎点倝缂氶鍛矉娴ｇ儤鏆忔慨婵勫€曢幆搴ㄥ礉閵娾斂鈧秵绂掗妷锕€绲瑰Δ鍌涱焽闁绱掗悢绯曞亾瑜戦崗?
                    : '婵縿鍊曢幆搴ㄥ礉閵娾斂鈧秹鎯勯鐓庮枀璁剧疆闁告艾鐗忛幃?
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('鍏抽棴'),
          ),
          ElevatedButton(
            onPressed: () async {
              // 浣跨敤builder闁告垼濮ら弳鐔兼儍閸掝柉alogContext闁告瑥鍊归弳?              // 鍏抽棴閻庣數顢婇惁钘夘浖?              Navigator.pop(dialogContext);
              // 闁圭瑳鍡╂斀鐎殿喖鍊归鐐哄箼瀹ュ嫮绋?              await _toggleStartupApp(app, !app.isEnabled);
            },
            child: Text(app.isEnabled ? '缂佸倷鑳堕弫? : '鍚敤'),
          ),
        ],
      ),
    );
  }

  // 闁哄瀚紓鎾舵嫚閿旇棄鍓伴悶?  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SystemOptimizerProvider>(context);
    final startupApps = provider.state.startupApps;
    final hasError = provider.state.error != null || _errorMessage != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('闁告凹鍨版慨鈺傘亜閸︻収鍚€闁荤偛妫楀▍?),
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('閺囧瓨鏌?),
            onPressed: _loadStartupItems,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: const Text('濞戞挴鍋撻梺娆惧枙缁鳖參宕?),
            onPressed: _optimizeAllStartupApps,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 闂佹寧鐟ㄩ銈夊箵閹邦喓浠?            if (hasError)
              Card(
                elevation: 4,
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('闂佹寧鐟ㄩ?, style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold,
                          color: Colors.red)),
                      const SizedBox(height: 8),
                      Text(_errorMessage ?? provider.state.error ?? '闁哄牜浜為悡锟犳煥濞嗘帩鍤?),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadStartupItems,
                        child: const Text('闂佹彃绉烽惁?),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 闁告梻濮惧ù鍥箵閹邦喓浠?            if (_isLoading && !hasError)
              const Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('婵繐绲藉﹢顏堝礉閻樼儤绁伴柛姘煎灠婵晜銇?..'),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 闁告凹鍨版慨鈺傘亜閸︻厾鍩犻悹浣测偓韫箚闁?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('闁告凹鍨版慨鈺傘亜閸︻厾鍩犻悹?, 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard(
                          '闁诡剝顕ч幆搴ㄥ礉閵娾斂鈧?, 
                          startupApps.length.toString(),
                          Colors.blue,
                        ),
                        _buildStatCard(
                          '鐎瑰憡褰冮幆搴ㄦ偨?, 
                          startupApps.where((app) => app.isEnabled).length.toString(),
                          Colors.green,
                        ),
                        _buildStatCard(
                          '鐎规瓕灏欓々锕傛偨?, 
                          startupApps.where((app) => !app.isEnabled).length.toString(),
                          Colors.grey,
                        ),
                        _buildStatCard(
                          '濡ゅ倹锕㈤ˉ鎾绘⒔閳哄懌鈧?, 
                          startupApps.where((app) => _getRiskLevel(app) == '濡ゅ倹锕㈤ˉ鎾绘⒔? || _getRiskLevel(app) == '濞戞搩鍙冮悵顔筋槹鎼淬劍鐝?).length.toString(),
                          Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 杩涘害闁告粌鐬兼慨鎼佸箑?            if (_isOptimizing)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(value: _progress),
                      const SizedBox(height: 16),
                      Text(_statusMessage, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // 闁告凹鍨版慨鈺傘亜閻熸澘鐏欓悶?            const Text('闁告凹鍨版慨鈺傘亜閻熸澘鐏欓悶?, 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            if (startupApps.isEmpty && !_isLoading)
              const Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: Text('闁哄牜浜濇竟姗€宕氶弶鎸庡剻闁告柣鍔戦妴?),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: startupApps.length,
                itemBuilder: (context, index) {
                  final app = startupApps[index];
                  final riskLevel = _getRiskLevel(app);
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    child: InkWell(
                      onTap: () => _showStartupAppDetails(app),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      app.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      app.executable.length > 50
                                          ? '${app.executable.substring(0, 50)}...'
                                          : app.executable,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: app.isEnabled,
                                  onChanged: (value) {
                                    // 闁烩晛鐡ㄧ敮瀵告嫬閸愵亝鏆忕€殿喖鍊归鐐哄礄閼恒儲娈堕柨娑樼焸娴尖晠宕楀鍛含onChanged闁搞儳鍋犻惃鐔哥▔椤撴繂鈻忛柣鈶╂殕sync/await
                                    _toggleStartupApp(app, value);
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(
                                        app.priority,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      backgroundColor: app.priority == 'High'
                                          ? Colors.orange.shade200
                                          : Colors.blue.shade200,
                                      labelStyle: const TextStyle(fontSize: 10),
                                    ),
                                    const SizedBox(width: 8),
                                    Chip(
                                      label: Text(
                                        app.source,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      backgroundColor: Colors.grey.shade200,
                                      labelStyle: const TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getRiskColor(riskLevel),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    riskLevel,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 24),

            // 闁告凹鍨版慨鈺傘亜闁稓鍠橀柛鏍ㄧ墪缂傛挾鎷?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('濞村吋锚鐎垫彃顕欐ウ娆惧敶', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    const Text(
                      '闁告凹鍨版慨鈺傘亜閸︻収鍚€闁荤偛妫楄ぐ鍙夌閵夛附绠掗柡浣哥墛瑜颁焦顨囧Ο濂稿厙缂備胶鍠庨幆搴ㄥ礉閵娾斁鍋撻悢宄邦唺闁告粌鐭佺换宥囨偘鐏為敮鍋撹閸忔﹢濡撮崒娆庣鞍濞戞挸顑嗗Σ鍛婄▔閳ь剚绂嶅☉妯肩处閻犱緡鍣槐?,
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    _buildTip('缂佸倷鑳堕弫銈嗙▔瀹ュ懐绠戦悷鏇氳兌濞堟垹绮璺ㄧ憦闁哄倻鎳撶花鏌ユ偨閵娿儲鍎欓柛鏂诲姂閵嗗秹鏁嶅畝鈧竟鎺楀礆椤愶絾笑闁哄洤鐡ㄩ弻濠囧闯閵娿儲瀚查柛鏂烘櫆婢ф粎鐚鹃懡銈傛煠閹?),
                    _buildTip('濞ｅ洦绻勯弳鈧紒顖濆吹缁缚绠涢崨閭︽矗闁哄牆绉存慨鐔煎椽鐏炵晫鍩楅柣顫妼缁ㄦ煡鎮介妸褎鐣遍柛姘煎灠婵晜銇?),
                    _buildTip('閻庤纰嶅﹢鈩冾梾濞村鍎查弻濠勨偓鐟邦槼椤ュ﹥鎯旈弮鍌涙殢鏄惁婵烇綀顕ф慨鐐寸閸℃鍎欓柛鏂诲姂閵?),
                    _buildTip('濡ゅ倹眉缁鳖參宕楅崼銏ょ崜闁汇劌瀚板顏嗗寲閼姐倗鍩犻柛姘煎灠婵晜銇勮ぐ鎺嗗亾濮橆剛鍩楅柛娆樺灟娴滄帞绮嬫担鐑樻殢'),
                    _buildTip('闁哄本鍔掔花鐑樻償閺冨倹鏆忛柨娑樼墕椤┭囧级閳ь剙袙閹烘洝鎷ù鐘侯啇缁辨岸宕ｉ婵嗗幋闂傚洠鍋撻悷鏇氭缁绘岸骞愭担钘夋闁告凹鍨版慨鈺傜閵夛箑绲瑰〒姘☉閻ｎ剟寮紙鐘电闁?),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 闁哄瀚紓鎾剁磼閻旀椿鍚€闁告绱曟晶?  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 闁哄瀚紓鎾愁嚈妤︽鍞村?  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
\n\n

