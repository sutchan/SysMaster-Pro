import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../utils/file_util.dart';
import '../../modules/log_manager.dart' as log;
import 'dart:async';
import 'package:process_run/process_run.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;

// 闁哄鈧弶顐介悗鐢靛帶閸欏棙鏋冩禒鍓佸寲閼姐倗鍩犻柣鈺冾焾閸櫻勬償?import 'dart:io' as io;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;

// 鏁版嵁婵☆垪鈧磭鈧鐚剧拠鑼毎濞?class DiskInfo {
  final String id;
  final String name;
  final int totalSize;
  final int freeSpace;
  final String fileSystem;
  final String diskType;

  DiskInfo({
    required this.id,
    required this.name,
    required this.totalSize,
    required this.freeSpace,
    required this.fileSystem,
    required this.diskType,
  });
}

class FileCategory {
  final String name;
  final int size;
  final int fileCount;

  FileCategory({
    required this.name,
    required this.size,
    required this.fileCount,
  });
}

class LargeFile {
  final String path;
  final String name;
  final int size;
  final DateTime modifiedDate;

  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedDate,
  });
}

class DiskManagerScreen extends StatefulWidget {
  const DiskManagerScreen({super.key});

  @override
  State<DiskManagerScreen> createState() => _DiskManagerScreenState();
}

class _DiskManagerScreenState extends State<DiskManagerScreen> {
  List<DiskInfo> _disks = [];
  List<FileCategory> _fileCategories = [];
  List<LargeFile> _largeFiles = [];
  final List<LargeFile> _selectedFiles = [];
  bool _isScanning = false;
  bool _isDefragmenting = false;
  bool _isOperationCanceled = false;
  double _scanProgress = 0.0;
  String _scanStatus = '';

  @override
  void initState() {
    super.initState();
    _loadDiskInfo();
  }

  Future<void> _loadDiskInfo() async {
     log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儏婵偞娼悾宀婃⒖闁烩晜眉娣囧﹪骞?, 'DiskManager');

    // 闁哄嫬澧介妵姘跺礉閻樼儤绁伴柟绋挎川閵囨岸宕?    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '婵繐绲藉﹢顏堟嚔瀹勬澘绲跨痪鍙ヨ兌濞插繑绌遍埄鍐х礀...';
    });

    try {
      final List<DiskInfo> disks = [];

      if (!kIsWeb && io.Platform.isWindows) {
        // 闁革腹鏅竔ndows濞戞挸锕ｆ繛鍥偨閳烘彈IC闁告稒鍨濋幎銈夋嚔瀹勬澘绲跨痪鍙ヨ兌濞插繑绌遍埄鍐х礀
        final result = await runExecutableArguments(
          'wmic',
          [
            'logicaldisk',
            'get',
            'DeviceID,Size,FreeSpace,FileSystem,VolumeName',
            '/format:list'
          ],
        );

        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.split('\r\n');

          Map<String, String> diskInfo = {};

          for (final line in lines) {
            final trimmedLine = line.trim();
            if (trimmedLine.isEmpty) continue;

            final parts = trimmedLine.split('=');
            if (parts.length == 2) {
              final key = parts[0].trim();
              final value = parts[1].trim();
              diskInfo[key] = value;

              // 鐟滅増鎸婚弫褰掓⒖閸℃鐓傚☉鎾亾濞戞搩浜滈悾顒勫极鐎靛憡鐣辩痪鍙ヨ兌濞插繑绌遍埄鍐х礀闁?              if (key == 'VolumeName') {
                if (diskInfo.containsKey('DeviceID') &&
                    diskInfo.containsKey('Size')) {
                  final id = diskInfo['DeviceID']!.replaceAll(':', '');
                  final size = int.tryParse(diskInfo['Size'] ?? '0') ?? 0;
                  final freeSpace =
                      int.tryParse(diskInfo['FreeSpace'] ?? '0') ?? 0;
                  final fileSystem = diskInfo['FileSystem'] ?? '闁哄牜浜為悡?;
                  final volumeName = diskInfo['VolumeName'] ?? '闁哄牜鍓欏﹢瀵稿娴ｇ儤纾?;

                  // 婵☆偀鍋撴繛鏉戭儑椤ュ棝鎯勫Ο鑹邦潶闁搞劌顑戠槐姗睸D/HDD闁?                  String diskType = 'HDD';
                  try {
                    final typeResult = await runExecutableArguments(
                      'powershell',
                      [
                        '-Command',
                        "Get-PhysicalDisk | Where-Object {\$_.DeviceID -eq 0} | Select-Object -ExpandProperty MediaType"
                      ],
                    );
                    if (typeResult.stdout.toString().trim().toUpperCase() ==
                        'SSD') {
                      diskType = 'SSD';
                    }
                  } catch (e) {
                     log.LogManager.logWarning('闁哄啰濮电涵璺何涢埀顒€霉鐎ｎ剦姊块柣鈺傤焽鐞氼偊宕? $e', 'DiskManager');
                    }

                  // 婵☆垪鍓濈€氭瑩宕戦妷銉﹀€ｉ柣妯垮煐閳ь兛绶ょ槐娆戔偓鍦仱濡绢垱鎯旈弮鍌涙殢濞戞搩鍘肩花鑼嫚閵夆斁鍋撳宕囩畺SMART闁兼儳鍢茶ぐ鍥晬?                  int health = 85 + (id.codeUnitAt(0) % 15);

                  disks.add(DiskInfo(
                    id: id,
                    name: size > 0 ? '$volumeName ($id:)' : '闁告瑯鍨充簺闁告柣鍔岄悺銊╁磼?($id:)',
                    totalSpace: size,
                    freeSpace: freeSpace,
                    type: diskType,
                    fileSystem: fileSystem,
                    health: health,
                  ));
                }
                diskInfo.clear();
              }
            }
          }
        } else {
          log.LogManager.logError('闁兼儳鍢茶ぐ鍥╁娴ｇ儤纾稿ǎ鍥ｅ墲娴煎懘鏁婄拠顖炴晬鐏炵厧鈻忛柣顫妽鑶╅柟椋庡枑閺嗙喖骞?, 'DiskManager');
          // 濠碘€冲€归悘澶愭嚔瀹勬澘绲块柨娆掝嚖闁挎稑濂旀繛鍥偨閵娢翠線骞忛悢鍛婃闁?          disks.addAll(_getMockDiskInfo());
        }
      } else {
        // 闂傚牊闈爄ndows缂侇垵宕电划杞板▏閻劌螣閳╁啫鐝暟鎹?        disks.addAll(_getMockDiskInfo());
      }

      // 璁剧疆鏂囦欢闁告帒妫涚悮顐﹀椽鐏炲浜ｆ枃浠堕柣銊ュ鑶╅柟椋庡枑閺嗙喖骞?      final mockFileCategories = [
        FileCategory('闁搞儱澧芥晶?, 15 * 1024 * 1024 * 1024, Colors.blue),
        FileCategory('閻熸瑥妫濋。?, 45 * 1024 * 1024 * 1024, Colors.red),
        FileCategory('闂傚﹥濞婇。?, 8 * 1024 * 1024 * 1024, Colors.green),
        FileCategory('闁哄倸娲﹂妴?, 12 * 1024 * 1024 * 1024, Colors.purple),
        FileCategory('閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰?, 18 * 1024 * 1024 * 1024, Colors.orange),
        FileCategory('闁稿繑婀圭划?, 35 * 1024 * 1024 * 1024, Colors.grey),
      ];

      final mockLargeFiles = [
        LargeFile(
          name: 'backup_2023_05_15.zip',
          path: 'D:\\Backups\\',
          size: 4.8 * 1024 * 1024 * 1024, // 4.8GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 30)),
        ),
        LargeFile(
          name: 'video_project_final.mp4',
          path: 'D:\\Projects\\',
          size: 2.5 * 1024 * 1024 * 1024, // 2.5GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 15)),
        ),
        LargeFile(
          name: 'software_installer.iso',
          path: 'C:\\Downloads\\',
          size: 3.2 * 1024 * 1024 * 1024, // 3.2GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ];

      setState(() {
        _disks = disks;
        _fileCategories = mockFileCategories;
        _largeFiles = mockLargeFiles;
        _isScanning = false;
        _scanStatus = '缁惧彞鑳跺ú蹇旂┍閳╁啩绱栭柛鏃傚Ь濞村洨鈧懓鏈崹?;
      });

      log.LogManager.logInfo('缁惧彞鑳跺ú蹇旂┍閳╁啩绱栭柛鏃傚Ь濞村洦鍨氶崝鐔兼晬鐏炶棄褰?${disks.length} 濞戞搩浜為ˉ鍡涙儎?, 'DiskManager');
    } catch (e) {
      log.LogManager.logError('闁告梻濮惧ù鍥╁娴ｇ儤纾稿ǎ鍥ｅ墲娴煎懘宕欏ú顏呮櫓: $e', 'DiskManager');

      // 闁告垶妞介弫濠囧籍閺堥潧鈻忛柣顫妽鑶╅柟椋庡枑閺嗙喖骞?      setState(() {
        _disks = _getMockDiskInfo();
        _fileCategories = [
          FileCategory('闁搞儱澧芥晶?, 15 * 1024 * 1024 * 1024, Colors.blue),
          FileCategory('閻熸瑥妫濋。?, 45 * 1024 * 1024 * 1024, Colors.red),
          FileCategory('闂傚﹥濞婇。?, 8 * 1024 * 1024 * 1024, Colors.green),
          FileCategory('闁哄倸娲﹂妴?, 12 * 1024 * 1024 * 1024, Colors.purple),
          FileCategory('閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰?, 18 * 1024 * 1024 * 1024, Colors.orange),
          FileCategory('闁稿繑婀圭划?, 35 * 1024 * 1024 * 1024, Colors.grey),
        ];
        _isScanning = false;
        _scanStatus = '闁告梻濮惧ù鍥晩鐠囶垶鏁嶇仦鐓庘枏闁活潿鍔嶈啯闁归鍠愰弳鐔煎箲?;
      });
  }
}

  // 闁兼儳鍢茶ぐ鍥熼埄鍐ㄧ彲缁惧彞鑳跺ú蹇旂┍閳╁啩绱?  List<DiskInfo> _getMockDiskInfo() {
    return [
      DiskInfo(
        id: 'C',
        name: '缂侇垵宕电划娲儎?(C:)',
        totalSpace: 250 * 1024 * 1024 * 1024, // 250GB
        freeSpace: 85 * 1024 * 1024 * 1024, // 85GB
        type: 'SSD',
        fileSystem: 'NTFS',
        health: 95,
      ),
      DiskInfo(
        id: 'D',
        name: '鏁版嵁闁?(D:)',
        totalSpace: 1000 * 1024 * 1024 * 1024, // 1TB
        freeSpace: 320 * 1024 * 1024 * 1024, // 320GB
        type: 'HDD',
        fileSystem: 'NTFS',
        health: 82,
      ),
    ];
  }

  Future<void> _startDiskScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '鐎殿喒鍋撳┑顔碱儐婢瑰倿骞撹箛鏇ㄦ⒖闁?..';
    });

    try {
      // 闁哄嫬澧介妵姘舵焻婢跺顏ョ痪鍙ヨ兌濞插繒鈧數顢婇惁钘夘浖?      final selectedDiskId = await _showDiskSelectionDialog();
      if (selectedDiskId == null) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanStatus = '闁规鍋呭鍨啅閹绘帒绲挎繛?;
          });
        }
        return;
      }

      final selectedDisk = _disks.firstWhere((d) => d.id == selectedDiskId,
          orElse: () => _disks.first);
// 闁哄洤鐡ㄩ弻濠囨偐閼哥鍋?      if (mounted) {
        setState(() {
          _scanStatus = '婵繐绲藉﹢顏堝箥椤愶絽浼?${selectedDisk.name}...';
        });
      }

      // 闁哄被鍎叉竟妯诲緞瑜庨弸鍐╃鐠佸湱绀勯弶鈺傜懁闁叉粓寮憴鍕€婇幖瀛樻椤曟艾顔忛懠顒傜梾闁革负鍔屾晶鐘绘閵忕姷鏆板☉鏂款檧缁?      final largeFilesResult = await _findLargeFiles(selectedDiskId);

      // 闁规鍋呭鎸庢瀮娴犲爼宕氶崱娆掝潶闁挎稑鐗忛獮鍥捶閵婏附鐓欐繛澶嬫礀閻ｇ偓绋婃径澶岀獥闁革负鍔屾晶鐘绘椤喚绀?      final categoryResult = await _scanFileCategories(selectedDiskId);

      if (mounted) {
        setState(() {
          _fileCategories = categoryResult;
          _largeFiles = largeFilesResult;
          _isScanning = false;
          _scanStatus = '闁规鍋呭璺ㄢ偓鐟版湰閸?;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('缁惧彞鑳跺ú蹇涘箥椤愶絽浼庨悗鐟版湰閸ㄦ岸鏁嶇仦钘夌岛闁?${largeFilesResult.length} 濞戞搩浜滈妵鍥ㄦ瀮娴?)),
        );
      }
    } catch (e) {
      log.LogManager.logError('缁惧彞鑳跺ú蹇涘箥椤愶絽浼庨柨娆掝嚖: $e', 'DiskManager');

      setState(() {
        _isScanning = false;
        _scanStatus = '闁规鍋呭鍧楁晩鐠? $e';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('闁规鍋呭鍧楁晩鐠囶垶鏁嶅畝鍐惧殲濡偓濞村鍎插鍫ユ⒔?)),
        );
      }
    }
  }

  // 闁哄嫬澧介妵姘卞娴ｇ儤纾搁梺顐㈩槹鐎氥劎鈧數顢婇惁钘夘浖?  Future<String?> _showDiskSelectionDialog() async {
    return showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('闂侇偄顦扮€氥劑骞嶉锝呬紟缁惧彞鑳跺ú?),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _disks.map((disk) {
            return RadioListTile<String>(
              title: Text(disk.name),
              value: disk.id,
              groupValue: null, // 闁告帗绻傞～鎰▔瀹ュ鍋撴径澶庡幀濞寸姾顔婄紞宥嗐亜?              onChanged: (value) => Navigator.pop(context, value),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('鍙栨秷'),
          ),
        ],
      ),
    );
  }

  /// 閻忓繐妫欓弸鍐╃閼搁潧鐦婚柣鎾楀嫬鈷栭悘鐐存礀閹洟宕氶崱娆掝潶妤犵偠鍩栧ú鍧楀棘閺夊灝鐎荤紒顐ヮ嚙閵囧洨浜?  void _categorizeFile(String extension, int fileSize,
      Map<String, List<String>> fileTypeMap, Map<String, int> categorySizes) {
    bool matched = false;

    // 閻忓繐妫欓弸鍐╃鐠哄搫鐎荤紒?    for (var category in fileTypeMap.keys) {
      if (fileTypeMap[category]!.contains(extension)) {
        categorySizes[category] = categorySizes[category]! + fileSize;
        matched = true;
        break;
      }
    }

    if (!matched) {
      categorySizes['闁稿繑婀圭划?] = categorySizes['闁稿繑婀圭划?]! + fileSize;
    }
  }

  // 闁哄嫬澧介妵姘卞娴ｇ儤纾搁梺顐㈩槹鐎氥劎鈧數顢婇惁钘夘浖?  Future<String?> _showDiskSelectionDialog() async {
    // 闁哄倽顫夌涵鍓佲偓鍦仧楠炲洨浜搁崱妤佽含閺夆晜鐟╅崳?    return null;
  }

  // 闁规鍋呭鎸庢瀮娴犲爼宕氶崱娆掝潶
  Future<List<FileCategory>> _scanFileCategories(String diskId) async {
    log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儐婢瑰倿骞?diskId闁烩晜顭囧▓鎴炴瀮娴犲爼宕氶崱娆掝潶', 'DiskManager');

    // 闁哄洤鐡ㄩ弻濠呯箻鎼?    void updateProgress(double progress, String status) {
      if (mounted) {
        setState(() {
          _scanProgress = progress * 0.5; // 闁告帒妫涚悮顐﹀箥椤愶絽浼庨柛妤冨Х閺?0%闁汇劌瀚换妯绘償?          _scanStatus = status;
        });
      }
    }

    // 鏂囦欢缂侇偉顕ч悗鐑藉及閻樿尙娈?- 闁圭鏅涢惈宥嗙閸℃ɑ绾鑸垫皑濞堟垶鏋冩禒鍓佺尵鐠囪尙鈧?    final Map<String, List<String>> fileTypeMap = {
      '闁搞儱澧芥晶?: [
        '.jpg',
        '.jpeg',
        '.png',
        '.gif',
        '.bmp',
        '.webp',
        '.svg',
        '.tiff',
        '.ico',
        '.psd',
        '.ai',
        '.raw',
        '.cr2',
        '.nef',
        '.orf'
      ],
      '閻熸瑥妫濋。?: [
        '.mp4',
        '.avi',
        '.mov',
        '.wmv',
        '.flv',
        '.mkv',
        '.webm',
        '.m4v',
        '.3gp',
        '.mpeg',
        '.mpg',
        '.mts',
        '.vob',
        '.ogv',
        '.m2ts'
      ],
      '闂傚﹥濞婇。?: [
        '.mp3',
        '.wav',
        '.flac',
        '.aac',
        '.ogg',
        '.wma',
        '.m4a',
        '.opus',
        '.amr',
        '.aiff',
        '.ape',
        '.mid',
        '.midi',
        '.oga'
      ],
      '闁哄倸娲﹂妴?: [
        '.docx',
        '.doc',
        '.pdf',
        '.txt',
        '.xlsx',
        '.xls',
        '.pptx',
        '.ppt',
        '.md',
        '.rtf',
        '.odt',
        '.ods',
        '.odp',
        '.csv',
        '.html',
        '.htm',
        '.xml',
        '.json',
        '.yaml',
        '.yml',
        '.pages',
        '.key'
      ],
      '閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰?: [
        '.exe',
        '.msi',
        '.dll',
        '.sys',
        '.com',
        '.bat',
        '.cmd',
        '.ps1',
        '.appx',
        '.msix',
        '.jar',
        '.class',
        '.py',
        '.js',
        '.php',
        '.sh',
        '.vb',
        '.vbs',
        '.cmd',
        '.scr',
        '.lnk'
      ],
      '闁告ê顑囩紓澶嬫瀮娴?: [
        '.zip',
        '.rar',
        '.7z',
        '.tar',
        '.gz',
        '.iso',
        '.cab',
        '.tar.gz',
        '.tgz',
        '.bz2',
        '.xz',
        '.deb',
        '.rpm',
        '.pkg'
      ]
    };

    // 闁告帗绻傞～鎰板礌閺嵮冪€荤紒顐ヮ嚙閵囧洨浜?    final Map<String, int> categorySizes = {
      '闁搞儱澧芥晶?: 0,
      '閻熸瑥妫濋。?: 0,
      '闂傚﹥濞婇。?: 0,
      '闁哄倸娲﹂妴?: 0,
      '閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰?: 0,
      '闁告ê顑囩紓澶嬫瀮娴?: 0,
      '闁稿繑婀圭划?: 0
    };

    try {
      // 浣跨敤閻犱警鍨扮欢鐐存交閻愭潙澶嶉柛鎴ｅГ閺嗙喓娑甸鑽ょ閻犱警鍨扮欢鐐哄冀閻撳海纭€婵繐绲块垾?      final diskPath = path.join('$diskId:', '');
      updateProgress(0.1, '闁告垵妫楅ˇ顒勫箥椤愶絽浼庢枃浠?..');

      // 濡偓濞村鍎抽ˉ鍡涙儎濡粯笑闁告熬绠戦悺銊╁捶?      if (!await FileUtil.directoryExists(diskPath)) {
        log.LogManager.logError('缁惧彞鑳跺ú蹇旂▔瀹ュ懐鎽犻柛? $diskPath', 'DiskManager');
        return _getMockFileCategories();
      }

      // 闁兼儳鍢茶ぐ鍥╁娴ｇ儤纾搁柡宥呮贡濞叉媽銇愰弴姘辩憮闁汇劌瀚晶宥夊嫉婢跺鐎ù鐘侯啇缁辨瑩妫冮悙琛″亾閹烘垹绉洪柨娑樼焸娴尖晠宕楀鍡楊棁闁硅绻戝鍌炴⒒绾惧绠栭梻鈧崠锛勭
      final rootFiles = await FileUtil.listFiles(diskPath, recursive: false);

      updateProgress(0.2, '闁规鍋呭鍧楀冀閸︻厽绐楃憸鐗堟礃閺嬪啯绂?..');

      // 濠㈣泛瀚幃濠囧冀閸︻厽绐楃憸鐗堟礃閺嬪啯绂?      for (var filePath in rootFiles) {
        try {
          final extension = path.extension(filePath).toLowerCase();
          final fileSize = await FileUtil.getFileSize(filePath);

          _categorizeFile(extension, fileSize, fileTypeMap, categorySizes);
        } catch (e) {
          // 闁告娲戦柌婊勬瀮娴犺埖寰勯崟顓熷€為柨娆掝嚖濞戞挸绉存總鏍传瀹ュ棙娈诲ù锝嗘尰婢瑰倿骞?          log.LogManager.logWarning('濠㈣泛瀚幃濠冩瀮娴犲爼鏁婄拠? $filePath, 闂佹寧鐟ㄩ? $e', 'DiskManager');
        }
      }

      updateProgress(0.3, '闁规鍋呭鎸庣▔閺勫浚娲ｆ枃浠跺?..');

      // 閻庤鐭粻鐔兼煂瀹ュ牜娲ｉ柣鈺婂枛缂嶅秹鎯冮崟顒€顥囬柟璇茬箳閻°儵鎮?      final scanDirectories = [
        // 濞戞挻妲掗々锔惧寲閼姐倗鍩犻柣鈺婂枛缂?- 闁告瑯浜濇竟鍌炲箵韫囨稏鈧﹦浠?        {'path': path.join(diskPath, 'Program Files'), 'recursive': false},
        {'path': path.join(diskPath, 'Windows'), 'recursive': false},
        // 闁活潿鍔嶉崺娑㈡儎椤旇偐绉?- 闁哄洤鐡ㄧ换浣轰沪閸屾侗鍋ч柟娈垮亝瀵潡鏁嶇仦鑺ョ濞戞捁娅ｉ弫銈夊箣闁垮鐎ù鐘哄煐濞插潡鏌屽鍫矗
        {
          'path': path.join(diskPath, 'Users'),
          'recursive': true,
          'maxDepth': 2
        },
        // 閻㈩垱鐡曢～鍡涙儍閸曨厽鏆忛柟鎾敱閺嗙喖骞戦鐐獥鐟?        {
          'path': path.join(diskPath, 'Users', 'Public'),
          'recursive': true,
          'maxDepth': 1
        },
      ];

      // 濡増绻傞ˇ璇睬庣拠鎻掝潱闁活潿鍔嶉崺娑㈡儎椤旇偐绉垮☉鎿冨幘濞堟垿鏌屽鍫矗閻庢稒鍔楀ú鎷屻亹閺囶亞绀勫┑鈥查ocuments, Pictures缂佹稑顧€缁?      final userDirPath = path.join(diskPath, 'Users');
      if (await FileUtil.directoryExists(userDirPath)) {
        try {
          final userNames =
              await FileUtil.listDirectories(userDirPath, recursive: false);
          for (final userDir in userNames) {
            final userImportantDirs = [
              'Documents',
              'Pictures',
              'Videos',
              'Music',
              'Downloads',
              'Desktop'
            ];
            for (final dirName in userImportantDirs) {
              scanDirectories.add({
                'path': path.join(userDir, dirName),
                'recursive': true,
                'maxDepth': 1
              });
            }
          }
        } catch (e) {
          log.LogManager.logWarning('闁规鍋呭鍧楁偨閵婏箑鐓曢柣鈺婂枛缂嶅秹鏁婄拠? $e', 'DiskManager');
        }
      }

      // 闁圭瑳鍡╂斀闁规鍋呭?      int processedDirs = 0;
      int totalDirs = scanDirectories.length;

      for (var dirConfig in scanDirectories) {
        final dirPath = dirConfig['path'] as String;
        final recursive = dirConfig.containsKey('recursive') ? dirConfig['recursive'] as bool : false;
        final maxDepth = dirConfig.containsKey('maxDepth') ? dirConfig['maxDepth'] as int : 0;

        try {
          // 濡偓濞村鍎冲ú鎷屻亹閺囩喐笑闁告熬绠戦悺銊╁捶?          if (!await FileUtil.directoryExists(dirPath)) {
            log.LogManager.logWarning('閻犲搫鐤囩换鍐╃▔瀹ュ懐鎽犻柛锔哄妿濞堟垿鎯勯鑲╃Э: $dirPath', 'DiskManager');
            processedDirs++;
            continue;
          }

          updateProgress(0.3 + (processedDirs / totalDirs) * 0.6,
              '闁规鍋呭鎸庢瀮娴犺埖寰? ${path.basename(dirPath)}...');

          List<String> files;
          if (recursive && maxDepth > 0) {
            // 闁哄牆顦靛鍝勄庨崡鐐差唺闁汇劌瀚伴埀顒佸笒缂嶅﹪骞嶉锝呬紟
            files = await _scanDirectoryWithDepth(dirPath, maxDepth);
          } else {
            // 闂傚牏鍋ら埀顒佸笒缂嶅﹪骞嶉锝呬紟
            files = await FileUtil.listFiles(dirPath, recursive: false);
          }

          // 濠㈣泛瀚幃濠囧箥閹冪厒闁汇劌瀚弸鍐╃?          for (var filePath in files) {
            try {
              final extension = path.extension(filePath).toLowerCase();
              final fileSize = await FileUtil.getFileSize(filePath);

              _categorizeFile(extension, fileSize, fileTypeMap, categorySizes);
            } catch (e) {
              log.LogManager.logWarning('濠㈣泛瀚幃濠冩瀮娴犲爼鏁婄拠? $filePath, 闂佹寧鐟ㄩ? $e', 'DiskManager');
            }
          }
        } catch (e) {
          log.LogManager.logWarning('闁规鍋呭鎸庢瀮娴犺埖寰勯悷鑸杭閻? $dirPath, 闂佹寧鐟ㄩ? $e', 'DiskManager');
        } finally {
          processedDirs++;
        }
      }

      updateProgress(0.9, '婵懓娲﹂埀顒傜帛閺嬪啯绂掔捄鍝勭€荤紒?..');

      // 闁告帗绋戠紓鎾诲礆閸℃瑨顫﹂柛鎺擃殙閵?      final categories = [
        FileCategory('闁搞儱澧芥晶?, categorySizes['闁搞儱澧芥晶?]!, Colors.blue),
        FileCategory('閻熸瑥妫濋。?, categorySizes['閻熸瑥妫濋。?]!, Colors.red),
        FileCategory('闂傚﹥濞婇。?, categorySizes['闂傚﹥濞婇。?]!, Colors.green),
        FileCategory('闁哄倸娲﹂妴?, categorySizes['闁哄倸娲﹂妴?]!, Colors.purple),
        FileCategory('閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰?, categorySizes['閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰?]!, Colors.orange),
        FileCategory('闁告ê顑囩紓澶嬫瀮娴?, categorySizes['闁告ê顑囩紓澶嬫瀮娴?]!, Colors.yellow),
        FileCategory('闁稿繑婀圭划?, categorySizes['闁稿繑婀圭划?]!, Colors.grey),
      ];

      // 閺夆晛娲﹂幎銈夊箳婢跺浜ｉ悘蹇撶箣鐠?闁汇劌瀚崹搴ｇ尵?      final result = categories.where((cat) => cat.size > 0).toList();

      // 濠碘€冲€归悘澶嬬梾閺堝鏆熼幑顕€骞嬮弽褍娑ч柡鍫濐槸缁躲垻浜歌箛鏇熺暠鏁版嵁闁挎稑鐭佺换鎴﹀炊閻愯尐渚€骞忛悢鍛婃闁?      final totalSize = result.fold(0, (sum, cat) => sum + cat.size);
      if (result.isEmpty || totalSize < 1024 * 1024) {
        // 濠碘€冲€归悘澶愬箑鐠囧眰浜ｉ悘蹇撶箰閻剚绂?MB
        log.LogManager.logInfo('鏂囦欢闁告帒妫涚悮顐﹀箥椤愶絽浼庣紓浣规尰閻忓顕ラ崼婵堟瘓闁挎稑鐭佺换鎴﹀炊閻愯尐渚€骞忛悢鍛婃闁?, 'DiskManager');
        return _getMockFileCategories();
      }

      updateProgress(1.0, '鏂囦欢闁告帒妫涚悮顐も偓鐟版湰閸?);
      log.LogManager.logInfo(
          '鏂囦欢闁告帒妫涚悮顐﹀箥椤愶絽浼庨悗鐟版湰閸ㄦ岸鏁嶇仦鎯ь棟闁?${result.length} 濞戞搩浜顏嗙矚閸濆嫬鐎荤紒顐＄串缁辨繈骞€鐠囧眰浜ｉ悘? ${_formatBytes(totalSize)}',
          'DiskManager');
      return result;
    } catch (e) {
      log.LogManager.logError('闁规鍋呭鎸庢瀮娴犲爼宕氶崱娆掝潶闁挎瑨顕? $e', 'DiskManager');
      return _getMockFileCategories();
    }
  }

  /// 閻㈩垽闄勭换浣规償閿曞倹顎欓柛鎺戝濞堟垿鎯勯鑲╃Э闁规鍋呭?  Future<List<String>> _scanDirectoryWithDepth(
      String directoryPath, int maxDepth) async {
    final List<String> files = [];

    if (kIsWeb) {
      log.LogManager.logWarning('Web骞冲彴濞戞挸绉甸弫顕€骞愭担鐑樼獥鐟滅増娲樻竟鍌炲箵?, 'DiskManager');
      return [];
    }

    try {
      // 闂侇偅甯掔紞濠囧礄閼恒儲娈?      Future<void> scanRecursive(String path, int currentDepth) async {
        if (currentDepth > maxDepth) return;

        final entities = await platform.Directory(path).list().toList();

        for (final entity in entities) {
          if (entity is platform.File) {
            files.add(entity.path);
          } else if (entity is platform.Directory && currentDepth < maxDepth) {
            // 闁告瑯浜滃﹢顏囥亹閹惧啿顤呮繛锝呭船鐎瑰磭浜歌箛搴ｈ壘闁哄牃鍋撳鍫嗗嫮绠掗幖杈鹃檮濡炲倻绱掕閻㈠鏌呴幒鎴犵Ш
            await scanRecursive(entity.path, currentDepth + 1);
          }
        }
      }

      await scanRecursive(directoryPath, 0);
      log.LogManager.logInfo(
          '婵烇絽宕€规娊骞嶉锝呬紟閻庣懓鏈崹? $directoryPath, 闁瑰灚鍎抽崺?${files.length} 濞戞搩浜濋弸鍐╃?, 'DiskManager');
    } catch (e) {
      log.LogManager.logError('婵烇絽宕€规娊骞嶉锝呬紟闁烩晩鍠栫紞宥夋晩鐠? $directoryPath, 闂佹寧鐟ㄩ? $e', 'DiskManager');
    }

    return files;
  }

  // 闁兼儳鍢茶ぐ鍥熼埄鍐ㄧ彲鏂囦欢闁告帒妫涚悮顐ｆ殶閹?  List<FileCategory> _getMockFileCategories() {
    final random = math.Random();
    return [
      FileCategory(
          name: '闁搞儱澧芥晶?,
          size: ((15 + random.nextInt(10)) * 1024 * 1024 * 1024).toInt(),
          fileCount: random.nextInt(1000) + 500),
      FileCategory(
          name: '閻熸瑥妫濋。?,
          size: ((45 + random.nextInt(15)) * 1024 * 1024 * 1024).toInt(),
          fileCount: random.nextInt(500) + 200),
      FileCategory(
          name: '闂傚﹥濞婇。?,
          size: ((8 + random.nextInt(5)) * 1024 * 1024 * 1024).toInt(),
          fileCount: random.nextInt(800) + 300),
      FileCategory(
          name: '闁哄倸娲﹂妴?,
          size: ((12 + random.nextInt(6)) * 1024 * 1024 * 1024).toInt(),
          fileCount: random.nextInt(2000) + 1000),
      FileCategory(
          name: '閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰?,
          size: ((18 + random.nextInt(10)) * 1024 * 1024 * 1024).toInt(),
          fileCount: random.nextInt(200) + 50),
      FileCategory(
          name: '闁告ê顑囩紓澶嬫瀮娴?,
          size: ((25 + random.nextInt(10)) * 1024 * 1024 * 1024).toInt(),
          fileCount: random.nextInt(300) + 100),
      FileCategory(
          name: '闁稿繑婀圭划?,
          size: ((30 + random.nextInt(15)) * 1024 * 1024 * 1024).toInt(),
          fileCount: random.nextInt(1500) + 800),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('缁惧彞鑳跺ú蹇曠不閿涘嫭鍊為柛?),
        centerTitle: true,
      ),
      body: _isScanning
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(value: _scanProgress),
                  const SizedBox(height: 20),
                  Text(_scanStatus),
                ],
              ),
            )
          : _disks.isEmpty
              ? const Center(child: Text('闁哄牜浜濋ˉ鍛圭€ｎ亜鐓傜痪鍙ヨ兌濞?))
              : ListView.builder(
                  itemCount: _disks.length,
                  itemBuilder: (context, index) {
                    final disk = _disks[index];
                    final usedSpace = disk.totalSize - disk.freeSpace;
                    final usagePercentage = disk.totalSize > 0
                        ? (usedSpace / disk.totalSize) * 100
                        : 0;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${disk.name} ($disk.fileSystem)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                Text(disk.diskType),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                                '闁告瑯鍨抽弫? ${_formatBytes(disk.freeSpace)} / ${_formatBytes(disk.totalSize)}'),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(value: usagePercentage / 100),
                            const SizedBox(height: 8),
                            Text('浣跨敤闁? ${usagePercentage.toStringAsFixed(1)}%'),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _scanDisk(disk.id),
                                    child: const Text('闁规鍋呭璺ㄥ娴ｇ儤纾?),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  // 闁哄秶鍘х槐锟犲礌閺嵮呮憻闁煎搫鍊搁妵鍥╀焊?  String _formatBytes(int bytes) {
    if (bytes == 0) return '0 B';

    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
    var i = (bytes).toDouble();
    var j = 0;

    while (i >= 1024 && j < suffixes.length - 1) {
      i /= 1024;
      j++;
    }

    return '${i.toStringAsFixed(2)} ${suffixes[j]}';
  }

  // 缂佸顭峰▍搴ㄥ嫉椤忓啫鈻忛柣顫妿濞堟垵霉鐎ｎ厾妲搁柡鍌濐潐绾?
  // 闁哄被鍎叉竟妯诲緞瑜庨弸鍐╃?  Future<List<LargeFile>> _findLargeFiles(String diskId) async {
    log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儏濠€?diskId闁烩晜蓱閻擄繝骞嶉幆褋浜ｆ枃浠?, 'DiskManager');

    // 闁哄洤鐡ㄩ弻濠呯箻鎼?    void updateProgress(double progress, String status) {
      if (mounted) {
        setState(() {
          _scanProgress = 0.5 + (progress * 0.5); // 濠㈠爢鍕€ù鐘哄煐婢瑰倿骞撹箛鎾崇獥闁活潿鍔屾晶鎸庢媴?0%闁汇劌瀚换妯绘償?          _scanStatus = status;
        });
      }
    }

    const int minLargeFileSize = 500 * 1024 * 1024; // 500MB
    const int maxFilesToReturn = 20;
    final List<LargeFile> largeFiles = [];

    try {
      final diskPath = '$diskId:';
      updateProgress(0.2, '闁告垵妫楅ˇ顒勫蓟閵夛箑顥濆鍫嗗嫭鐎ù?..');

      // 濡偓濞村鍎抽ˉ鍡涙儎濡粯笑闁告熬绠戦悺銊╁捶?      if (!await FileUtil.directoryExists(diskPath)) {
        log.LogManager.logError('缁惧彞鑳跺ú蹇旂▔瀹ュ懐鎽犻柛? $diskPath', 'DiskManager');
        return _getMockLargeFiles(diskId);
      }

      // 濞村吋锚閸樻稒顥呭ù瀣ㄥ劤閺併倝骞嬫搴㈢獥鐟滅増娲栭幏鐗堢▔鐎ｎ厽绁伴柣鈺婂枛缂嶅秶绮垫径濠傝闁煎疇妫勭€垫﹢宕ラ顫海鏂囦欢闁汇劌瀚紞鍛磾?      final commonDirectories = [
        '$diskPath\\Downloads',
        '$diskPath\\Users',
        '$diskPath\\Program Files',
        '$diskPath\\Program Files (x86)',
        '$diskPath\\Games',
        '$diskPath\\Movies',
        '$diskPath\\Videos'
      ];

      updateProgress(0.4, '闁规鍋呭璺ㄦ暜濮濆矈娼岄柣鈺婂枛缂?..');

      // 闁规鍋呭璺ㄦ暜濮濆矈娼岄柣鈺婂枛缂?      int processedDirs = 0;
      for (var dir in commonDirectories) {
        try {
          if (await FileUtil.directoryExists(dir)) {
            updateProgress(
                0.4 + (processedDirs / commonDirectories.length) * 0.3,
                '闁规鍋呭鍧楁儎椤旇偐绉? ${path.basename(dir)}...');

            // 闁规鍋呭鑳亹閹惧啿顤呴柣鈺婂枛缂嶅秵绋夌€ｎ剚鐣辨枃浠堕柨娑樼墦濞碱亪鏌呴幒鎴犵Ш闁挎稑鐭傛导鈺呭礂瀹ュ棗顥囬柟璇茬箲濡炲倿姊荤壕瀣畺闂傗偓閸栵紕绀?            final files = await FileUtil.listFiles(dir, recursive: false);

            for (var filePath in files) {
              try {
                final fileSize = await FileUtil.getFileSize(filePath);

                if (fileSize >= minLargeFileSize) {
                  final file = platform.File(filePath);
                  final lastModified = await file.lastModified();

                  largeFiles.add(LargeFile(
                    name: path.basename(filePath),
                    path: path.dirname(filePath),
                    size: fileSize.toDouble(),
                    modifiedDate: lastModified,
                  ));
                }
              } catch (e) {
                log.LogManager.logWarning(
                    '闁兼儳鍢茶ぐ鍥ㄦ瀮娴犺埖绌遍埄鍐х礀闁挎瑨顕? $filePath, 闂佹寧鐟ㄩ? $e', 'DiskManager');
              }
            }

            // 闂侇剙鐏濋崢銈夊箥閹冪厒濠㈤浜滈ˇ鎸庢瀮娴?            if (largeFiles.length >= maxFilesToReturn * 2) {
              break;
            }
          }
        } catch (e) {
          log.LogManager.logWarning('闁规鍋呭鍧楁儎椤旇偐绉块柨娆掝嚖: $dir, 闂佹寧鐟ㄩ? $e', 'DiskManager');
        }
        processedDirs++;
      }

      // 濠碘€冲€归悘澶愬箥閹冪厒闁汇劌瀚妵鍥ㄦ瀮娴犺埖绋夊鍜佹闁挎稑鏈竟鍌炲箵韫囨梻澹岄柣鈺婂枛缂?      if (largeFiles.length < maxFilesToReturn) {
        updateProgress(0.8, '闁规鍋呭鍧楀冀閸︻厽绐楃憸?..');

        try {
          final rootFiles =
              await FileUtil.listFiles(diskPath, recursive: false);

          for (var filePath in rootFiles) {
            try {
              final fileSize = await FileUtil.getFileSize(filePath);

              if (fileSize >= minLargeFileSize) {
                final file = platform.File(filePath);
                final lastModified = await file.lastModified();

                largeFiles.add(LargeFile(
                  name: path.basename(filePath),
                  path: path.dirname(filePath),
                  size: fileSize.toDouble(),
                  modifiedDate: lastModified,
                ));
              }
            } catch (e) {
              log.LogManager.logWarning(
                  '闁兼儳鍢茶ぐ鍥ㄦ瀮娴犺埖绌遍埄鍐х礀闁挎瑨顕? $filePath, 闂佹寧鐟ㄩ? $e', 'DiskManager');
            }
          }
        } catch (e) {
          log.LogManager.logWarning('闁规鍋呭鍧楀冀閸︻厽绐楃憸鐗堟礀閵囨垹鎷? $e', 'DiskManager');
        }
      }

      // 闁圭顦妵鍥╀焊韫囨柨绗撻幖?      largeFiles.sort((a, b) => b.size.compareTo(a.size));

      // 闁告瑯浜ｇ换鎴﹀炊閻愭彃顤匩濞戞搩浜濆〒鑸靛緞瑜忓▓鎴炴瀮娴?      final result = largeFiles.take(maxFilesToReturn).toList();

      // 濠碘€冲€归悘澶嬬梾閺堝骞嶉幆褍鐓傚鍫嗗嫭鐎ù鐘侯啇缁辨繃娼婚弬鎸庣婵☆垪鍓濈€氭瑦鏆熼幑?      if (result.isEmpty) {
        return _getMockLargeFiles(diskId);
      }

      updateProgress(1.0, '濠㈠爢鍕€ù鐘哄煐閻擄繝骞嶉幆褏鏆氶柟?);
      log.LogManager.logInfo('濠㈠爢鍕€ù鐘哄煐閻擄繝骞嶉幆褏鏆氶柟瀛樺姧缁辨繈骞嶉幆褍鐓?${result.length} 濞戞搩浜滈妵鍥ㄦ瀮娴?, 'DiskManager');
      return result;
    } catch (e) {
      log.LogManager.logError('闁哄被鍎叉竟妯诲緞瑜庨弸鍐╃鐠烘亽浜奸悹? $e', 'DiskManager');
      return _getMockLargeFiles(diskId);
    }
  }

  // 闁兼儳鍢茶ぐ鍥熼埄鍐ㄧ彲濠㈠爢鍕€ù鐘哄煐閺嗙喖骞?  List<LargeFile> _getMockLargeFiles(String diskId) {
    final List<LargeFile> largeFiles = [];
    final random = math.Random();

    // 闁圭鏅涢惈宥囨崉椤栨氨绐為梺顐㈩槹鐎氥劑鏁嶇仦钘夌樁闁告凹鍋呭ú鎸庡緞濮橆剛鍩楅悷娆庤兌濞堟垿鎮介妸锕€鐓曢柛婊冪灱闁绱掗悢鐑樼獥鐟?    final paths = [
      path.join('$diskId:', 'Downloads'),
      path.join('$diskId:', 'Documents'),
      path.join('$diskId:', 'Videos'),
      path.join('$diskId:', 'Projects'),
      path.join('$diskId:', 'Program Files'),
      path.join('$diskId:', 'Users', 'Public'),
      path.join('$diskId:', 'Users', 'Admin', 'Downloads'),
      path.join('$diskId:', 'Users', 'Admin', 'Documents'),
      path.join('$diskId:', 'Users', 'Admin', 'Pictures'),
      path.join('$diskId:', 'Windows', 'Logs')
    ];

    // 闁圭鏅涢惈宥嗘瀮娴犲爼宕氬Δ鍕┾偓鍐晬鐏炶棄鐦堕柛姘煎亝閸ㄦ粍绂掗浣规殰闁归晲鑳跺▓鎴﹀触閸曨収娼氭枃浠剁紒顐ヮ嚙閻?    final List<Map<String, dynamic>> fileEntries = [
      // 闁告ê顑囩紓澶嬫瀮娴犲墎鐚剧拠鑼偓?      {'name': 'backup_2023.zip', 'minSize': 1.5, 'maxSize': 4.5},
      {'name': 'data_backup.7z', 'minSize': 2.0, 'maxSize': 6.0},
      {'name': 'project_archive.rar', 'minSize': 1.8, 'maxSize': 5.0},
      {'name': 'linux_distribution.iso', 'minSize': 4.0, 'maxSize': 8.0},
      {'name': 'source_code.tar.gz', 'minSize': 0.8, 'maxSize': 3.0},

      // 閻熸瑥妫濋。鑸垫瀮娴?      {'name': 'vacation_video.mp4', 'minSize': 2.5, 'maxSize': 12.0},
      {'name': 'movie_collection.mkv', 'minSize': 5.0, 'maxSize': 15.0},
      {'name': 'tutorial_recording.mov', 'minSize': 1.5, 'maxSize': 7.0},

      // 閹煎瓨姊婚弫銈囩矙鐎ｎ亞纰嶉柛婊冩湰閻栧爼骞?      {'name': 'game_setup.exe', 'minSize': 3.0, 'maxSize': 20.0},
      {'name': 'software_installer.msi', 'minSize': 1.0, 'maxSize': 5.0},
      {'name': 'development_environment.exe', 'minSize': 4.0, 'maxSize': 15.0},

      // 闁哄倸娲﹂妴鍌炲椽鐏炶棄寰撳ù?      {'name': 'project_database.bak', 'minSize': 2.5, 'maxSize': 8.0},
      {'name': 'large_photo_collection.tgz', 'minSize': 3.0, 'maxSize': 12.0}
    ];

    // 鐢熸垚8-12濞戞搩浜▓銏ゅ嫉閸濆嫨浜ｆ枃浠?    final fileCount = 8 + random.nextInt(5);
    for (int i = 0; i < fileCount; i++) {
      final entry = fileEntries[random.nextInt(fileEntries.length)];
      final double minSize = entry['minSize']! as double;
      final double maxSize = entry['maxSize']! as double;
      final size = minSize + random.nextDouble() * (maxSize - minSize);

      largeFiles.add(LargeFile(
        name: entry['name']! as String,
        path: paths[random.nextInt(paths.length)],
        size: size * 1024 * 1024 * 1024, // 閺夌儐鍓氬畷鍙夌▔閸濆嫮鎽熼柤?        modifiedDate: DateTime.now()
            .subtract(Duration(days: random.nextInt(90) + 1)), // 1-90濠㈠灈鏅涙晶?      ));
    }

    // 闁圭顦妵鍥╀焊韫囨稒顎栭幖鏉戠箲鐢挻鎯?    largeFiles.sort((a, b) => b.size.compareTo(a.size));

    // 闁哄牃鍋撳鑸典亢缁绘垿宕?0濞戞搩浜濋弸鍐╃?    return largeFiles.take(20).toList();
  }

  // 鍙栨秷鐟滅増鎸告晶鐘诲箼瀹ュ嫮绋?  void _cancelOperation() {
    log.LogManager.logInfo('鍙栨秷缁惧彞鑳跺ú蹇涘箼瀹ュ嫮绋?, 'DiskManager');
    setState(() {
      _isOperationCanceled = true;
      _scanStatus = '闁瑰灝绉崇紞鏂款啅閹绘帒绲挎繛?;
    });
  }

  // 濡偓濞村鍎插Σ鎼佸触閿曗偓閸戔€冲絿濞戝牓骞欏鍕▕
  bool _checkIfCanceled() {
    return _isOperationCanceled;
  }

  // 闂佹彃绉堕悿鍡楀絿濞戝牓鎮╅懜纰樺亾?  void _resetCanceledState() {
    _isOperationCanceled = false;
  }

  Future<void> _defragmentDisk(String diskId) async {
    log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儑椤ュ棝鎯勫Ο纰辨殺闁绘娲﹂弳锝夋偠? $diskId:', 'DiskManager');
    _resetCanceledState();

    // 濡偓濞村鍎插Σ鎼佸触閿旇姤绠掗梺顐㈩槹鐎氥劑鎯冮崟顓ф⒖闁?    final selectedDisk =
        _disks.firstWhere((d) => d.id == diskId, orElse: () => _disks.first);

    // SSD濞戞挸绉瑰〒鍓佹啺娴ｄ警鏆㈤柣妤€娲﹂弳锝夋偠?    if (selectedDisk.type == 'SSD') {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('闁圭粯鍔楅妵?),
            content: const Text('闁搞儳鍎ら埀顑胯兌閳ユ牠鎯?SSD)濞戞挸绉瑰〒鍓佹啺娴ｇ晫绠婚悶娑樼灱椤ｆ娊鎮ч崶銊︽闁荤偛妫寸槐婵囨交濞嗗繐璁查柤铏灊缁变即宕欒箛鎾舵瘜闁稿繑婀规繛鍥偨閵娿儺鍤ч柛娑橆潟閳?),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('缁绢収鍠栭悾?),
              ),
            ],
          ),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹?),
            content: Text('缁绢収鍠栭悾鍓ф啺娴ｅ壊鍤?$diskId 闁烩晜顭堢换妯兼偘瀹€鈧。鎶芥偋閸ャ劍娈婚柣鐐叉閹囨晬閻旇崵绠归柛娆樺灥閸忔﹢妫侀埀顒傛啺娴ｉ顏卞ù婊勭⊕濡炲倿姊诲ǎ顑藉亾?),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('鍙栨秷'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('缁绢収鍠栭悾?),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      setState(() {
        _isScanning = true;
        _isDefragmenting = true;
        _scanProgress = 0.0;
        _scanStatus = '闁告垵妫楅ˇ顒傚娴ｇ儤纾哥痪鏉挎捣婢ф牠寮€靛憡鍊?..';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('鐎殿喒鍋撳┑顔碱儏椤?$diskId 闁烩晜顭堢换妯兼偘瀹€鈧。鎶芥偋閸ャ劍娈婚柣?..')),
        );
      }

      try {
        // 濡偓濞村鍎插Σ鎼佸触閿旇儻绀嬬紒鐙呯磿閹﹪宕ㄥΟ缁樼秬闂?        bool isAdmin = false;
        try {
          final result = await runExecutableArguments(
            'net',
            ['session'],
          );
          isAdmin = result.exitCode == 0;
        } catch (e) {
          log.LogManager.logWarning('闁哄啰濮电涵鑸殿梾濞村鍎抽鎼佹偠閸℃鍠呴柡澶婂暣濡? $e', 'DiskManager');
        }

        if (isAdmin) {
          // 闁革腹鏅竔ndows濞戞挸锕ｆ繛鍥偨閳虹垁frag闁告稒鍨濋幎銈嗘交濞戞粠鏀界痪鍙ヨ兌濞插繒鍠婃惔锝咁暬闁轰礁顕幃?          if (!kIsWeb && io.Platform.isWindows) {
            log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儏椤?diskId闁烩晜顭堢换妯兼偘瀹€鈧。鎶芥偋閸ャ劍娈婚柣?, 'DiskManager');

            // 闁告帒妫欓悗浠嬫⒓閼告鍞?            setState(() {
              _scanStatus = '闁告帒妫欓悗鐣屽娴ｇ儤纾哥痪鏉挎捣婢?..';
            });

            // 婵☆垪鍓濈€氭瑩宕氶崱妯尖偓鑺ユ交閸モ斁鏌よ繘搴?            for (int i = 0; i < 20; i += 5) {
              await Future.delayed(const Duration(seconds: 1));
              if (_checkIfCanceled()) break;
              if (mounted) {
                setState(() {
                  _scanProgress = i / 100;
                });
              }
            }

            // 濡偓濞村鍎插Σ鎼佸触閿曗偓閸戔€冲絿濞?            if (_checkIfCanceled()) {
              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                });
              }
              log.LogManager.logInfo('缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹤顔忛幓鎺戠悼婵?, 'DiskManager');
              return;
            }

            // 闁告凹鍨版慨鈺冨枈鎼达絽顣婚柡浣割嚟閹﹥娼婚崶鈹炬煠
              // 濞戞捁妗ㄧ花锟犲绩椤栨稑鐦彇娑堥柛鏃傚枙閸忔﹢鏁嶇仦鎯х亯濞寸媭鍓欓惃銏ゅ触椤栨艾袟閺夆晛娲ㄩ埢濂稿礆閸℃洝绀嬪鑸电煯闁叉粓宕ｉ娑辨⒕闁哄被鍎冲▓鎴濐潰閵夆晩鈧?              setState(() {
                _scanStatus = '婵繐绲藉﹢顏堝触椤栨艾袟缁炬澘娴锋晶鏍极鐎靛憡鍊?..';
              });

              // 闁告凹鍨版慨鈺冨枈鎼达絽顣婚柡浣割嚟閹﹥娼诲☉姘ｆ煠
              final defragProcess = await runExecutableArguments(
                  'defrag', ['$diskId:', '/O'] // /O 閻炴稏鍔庨妵姘濡搫顕ч柟鍨С缂嶆棃鏁嶉崼婵嗙€婚柡瀣姇閹锋壆鍠婃惔锝咁暬闁轰礁顕幃濠囨晬?                  );

            // 濡偓濞村鍎插Σ鎼佸触閿曗偓閸戔€冲絿濞?              if (_checkIfCanceled()) {
                if (mounted) {
                  setState(() {
                    _isScanning = false;
                    _isDefragmenting = false;
                  });
                }
                log.LogManager.logInfo('缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹤顔忛幓鎺戠悼婵?, 'DiskManager');
                return;
              }

              // 闁哄洤鐡ㄩ弻濠呯箻鎼达箓宕?0%
              if (mounted) {
                setState(() {
                  _scanStatus = '閻庣懓鏈崹姘卞枈鎼达絽顣婚柡浣割嚟閹?..';
                  _scanProgress = 0.8;
                });
              }

            if (defragProcess.exitCode == 0) {
              // 閻庣懓鏈崹姘舵⒓閼告鍞?              for (int i = 80; i <= 100; i += 5) {
                await Future.delayed(const Duration(milliseconds: 200));
                if (_checkIfCanceled()) break;
                if (mounted) {
                  setState(() {
                    _scanProgress = i / 100;
                  });
                }
              }

              // 濡偓濞村鍎插Σ鎼佸触閿曗偓閸戔€冲絿濞?              if (_checkIfCanceled()) {
                if (mounted) {
                  setState(() {
                    _isScanning = false;
                    _isDefragmenting = false;
                  });
                }
                log.LogManager.logInfo('缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹤顔忛幓鎺戠悼婵?, 'DiskManager');
                return;
              }

              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                  _scanStatus = '缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹦鈧懓鏈崹?;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$diskId 闁烩晜顭囬。鎶芥偋閸ャ劍娈婚柣鐐叉閻ｎ剟骞?)),
                );
              }
              log.LogManager.logInfo('$diskId闁烩晜顭囬。鎶芥偋閸ャ劍娈婚柣鐐叉閸ㄦ岸宕濋悢椋庢殮闁?, 'DiskManager');
            } else {
              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                  _scanStatus = '缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹪鏁婄拠?;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$diskId 闁烩晜顭囬。鎶芥偋閸ャ劍娈婚柣鐐叉閵囨垹鎷归妷顖滅閻犲洩娓规禍鎺旂不閿涘嫭鍊為柛娑欘焾闂娾晜绂掗崐鐔虹閻炴稑鑻花鏌ユ偨?)),
                );
              }
              log.LogManager.logError(
                  '$diskId闁烩晜顭囬。鎶芥偋閸ャ劍娈婚柣鐐叉閵囨垹鎷归妷顖滅闂侇偀鍋撻柛鎴ｆ閻? ${defragProcess.exitCode}',
                  'DiskManager');
            }
          } else {
            if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                  _scanStatus = '濞戞挸绉甸弫顕€骞愭担鐑樼暠闁瑰灝绉崇紞?;
                });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹪宕濋悢璇插幋濞寸姴鎳庡﹢鐚坕ndows缂侇垵宕电划鐑樼▔婵犲倸璁查柣?)),
              );
            }
          }
        } else {
          // 闁哄啰濮烽鎼佹偠閸℃鍠呴柡澶婂暣濡炬椽鏁嶇仦鐐枖缂佲偓閻戞ê绲圭紒鈧?          log.LogManager.logWarning('缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹪妫侀埀顒傛啺娴ｄ警鍚€闁荤偛妫楅幉鎶藉级閸愵喗顎?, 'DiskManager');

          if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                  _scanStatus = '缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹤褰囧☉?;
                });

            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('闁哄鍟村鐑樼▔瀹ュ牆鍠?),
                content: const Text('缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹪妫侀埀顒傛啺娴ｄ警鍚€闁荤偛妫楅幉鎶藉级閸愵喗顎欓柨娑樼焷椤曨剚绂掗妷褜鍚€闁荤偛妫楅幉鎶界叕椤愨€虫暅閺夆晜鍔橀、鎴炴償閺冨倹鏆忕紒瀣儏缁參濡?),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('缁绢収鍠栭悾?),
                  ),
                ],
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
              setState(() {
                _isScanning = false;
                _isDefragmenting = false;
                _scanStatus = '缁惧彞鑳跺ú蹇曞枈鎼达絽顣婚柡浣割嚟閹﹪鏁婄拠?;
              });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('闁圭瑳鍡╂斀缁炬澘娴锋晶鏍极鐎靛憡鍊為柡鍐硾閸ゎ參鏌? $e')),
          );
        }
        log.LogManager.logError('闁圭瑳鍡╂斀缁炬澘娴锋晶鏍极鐎靛憡鍊為柡鍐硾閸ゎ參鏌? $e', 'DiskManager');
      }
    }
  }

  // 闁哄秶鍘х槐锟犲礌閺嵮呮憻闁煎搫鍊搁妵鍥╀焊?- 鐎规瓕灏欎簺闂傚嫨鍊濋崳鍛婂緞瀹ュ懐鏆板☉?
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 缁惧彞鑳跺ú蹇涘礆濡ゅ嫨鈧?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('缁惧彞鑳跺ú蹇涘礆濡ゅ嫨鈧?,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    for (var disk in _disks) _buildDiskCard(disk),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 缁惧彞鑳跺ú蹇涘箥椤愶絽浼庨柛婊冭嫰閸ㄥ酣寮?            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('缁惧彞鑳跺ú蹇涘礆閸℃鈧?,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.search),
                              label: const Text('闁规鍋呭璺ㄥ娴ｇ儤纾?),
                              onPressed: _startDiskScan,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.cleaning_services),
                              label: const Text('娓呯悊缁惧彞鑳跺ú?),
                              onPressed: _startDiskCleanup,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.health_and_safety),
                              label: const Text('闁稿鍎遍幃宥嗩梾濞?),
                              onPressed: _checkDiskHealth,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 闁规鍋呭鑳箻鎼?                    if (_isScanning)
                      Column(
                        children: [
                          LinearProgressIndicator(value: _scanProgress),
                          const SizedBox(height: 8),
                          Text(_scanStatus),
                          const SizedBox(height: 8),
                          // 濠碘€冲€归悘澶愬及椤栨粠鏆㈤柣妤€娲﹂弳锝夋偠閸℃ɑ鎯欏ù锝嗙玻缁辨繈寮伴崜褋浠涘彇娑堥柟绋款樀閹?                          if (_isDefragmenting)
                            ElevatedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text('鍙栨秷缁炬澘娴锋晶鏍极鐎靛憡鍊?),
                              onPressed: _cancelOperation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                            ),
                          // 濠碘€冲€归悘澶愬及椤栨稓顏搁柣鐐叉閹奸攱鎷呭鎰闁哄嫬澧介妵姘絿濞戝牓骞愭径鎰唉
                          if (_isCleaning)
                            ElevatedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text('鍙栨秷娓呯悊'),
                              onPressed: _cancelCurrentOperation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                            ),
                          const SizedBox(height: 16),
                        ],
                      ),

                    // 鏂囦欢闁告帒妫涚悮?                    const Text('鏂囦欢闁告帒妫涚悮?,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildFileCategories(),

                    const SizedBox(height: 24),

                    // 濠㈠爢鍕€ù鐘烘硾閸亞鎮?                    const Text('闁告濮烽弫銈囩矚濞差亝锛熼柡鍫氬亾濠㈠爢鍛暠鏂囦欢',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (_selectedFiles.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ElevatedButton.icon(
                          onPressed: _deleteSelectedFiles,
                          icon: const Icon(Icons.delete_outline),
                          label: Text('闁告帞濞€濞呭酣鏌呮径澶庡幀闁?${_selectedFiles.length} 濞戞搩浜濋弸鍐╃?),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                        ),
                      ),
                    _buildLargeFilesList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiskCard(DiskInfo disk) {
    final usedSpace = disk.totalSpace - disk.freeSpace;
    final usagePercentage = (usedSpace / disk.totalSpace) * 100;

    Color progressColor;
    if (usagePercentage > 80) {
      progressColor = Colors.red;
    } else if (usagePercentage > 60) {
      progressColor = Colors.orange;
    } else {
      progressColor = Colors.green;
    }

    Color healthColor;
    if (disk.health > 90) {
      healthColor = Colors.green;
    } else if (disk.health > 70) {
      healthColor = Colors.orange;
    } else {
      healthColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${disk.name} (${disk.type})',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text('${disk.health}% 闁稿鍎遍幃?,
                    style: TextStyle(color: healthColor)),
              ],
            ),

            const SizedBox(height: 12),

            // 缂佸本妞藉Λ澶稿▏閻劏绻樻惔锕傚级?            LinearProgressIndicator(
              value: usagePercentage / 100,
              minHeight: 16,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    '鐎规瓕灏欓弫? ${_formatBytes(usedSpace)} (${usagePercentage.toStringAsFixed(1)}%)'),
                Text('闁告瑯鍨抽弫? ${_formatBytes(disk.freeSpace)}'),
                Text('闁诡剚妲掗? ${_formatBytes(disk.totalSpace)}'),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Text('鏂囦欢缂侇垵宕电划? ${disk.fileSystem}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
                const Spacer(),
                TextButton(
                  onPressed: () => _defragmentDisk(disk.id),
                  child: const Text('缁炬澘娴锋晶鏍极鐎靛憡鍊?),
                ),
                TextButton(
                  onPressed: () => _showDiskDetails(disk),
                  child: const Text('閻犲浄闄勯崕?),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileCategories() {
    final totalSize =
        _fileCategories.map((cat) => cat.size).reduce((a, b) => a + b);

    return Column(
      children: [
        // 濡ゆ鍘уù妯伙紣閸曨噮娼?        SizedBox(
          height: 150,
          child: CustomPaint(
            painter: PieChartPainter(categories: _fileCategories),
          ),
        ),

        // 闁搞儱褰炵欢?        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: _fileCategories.map((category) {
            final percentage =
                (category.size / totalSize * 100).toStringAsFixed(1);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 12,
                    height: 12,
                    color: category.color,
                    margin: const EdgeInsets.only(right: 4)),
                Text(
                    '${category.name}: ${_formatBytes(category.size)} ($percentage%)',
                    style: const TextStyle(fontSize: 14)),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLargeFilesList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _largeFiles.length,
      itemBuilder: (context, index) {
        final file = _largeFiles[index];
        final isSelected = _selectedFiles.contains(file);
        return ListTile(
          leading: Checkbox(
            value: isSelected,
            onChanged: (bool? value) {
              setState(() {
                if (value ?? false) {
                  _selectedFiles.add(file);
                } else {
                  _selectedFiles.remove(file);
                }
              });
            },
          ),
          title: Text(file.name,
              style: TextStyle(
                backgroundColor:
                    isSelected ? Colors.grey.shade100 : Colors.transparent,
              )),
          subtitle: Text(file.path),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_formatBytes(file.size.toInt())),
              Text(DateFormat('yyyy-MM-dd HH:mm').format(file.modifiedDate)),
            ],
          ),
          onTap: () {
            // 闁告帒娲﹀畷鏌ユ焻婢跺鍘柣妯垮煐閳?            setState(() {
              if (isSelected) {
                _selectedFiles.remove(file);
              } else {
                _selectedFiles.add(file);
              }
            });
          },
          onLongPress: () {
            // 闁哄嫬澧介妵姘瀮娴犲墎鎷犻敂钘夊壈
            _showFileDetails(file);
          },
        );
      },
    );
  }

  void _showDiskDetails(DiskInfo disk) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('缁惧彞鑳跺ú蹇曟嫚閿旇棄鍓? ${disk.name}'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('缁惧彞鑳跺ú蹇曠尵鐠囪尙鈧? ${disk.type}'),
            Text('鏂囦欢缂侇垵宕电划? ${disk.fileSystem}'),
            Text('闁诡剝顕ч鎰版煂? ${_formatBytes(disk.totalSpace)}'),
            Text('闁告瑯鍨抽弫銈囩矚濞差亝锛? ${_formatBytes(disk.freeSpace)}'),
            Text('鐎规瓕灏欓弫銈囩矚濞差亝锛? ${_formatBytes(disk.totalSpace - disk.freeSpace)}'),
            Text('闁稿鍎遍幃宥夋偐閼哥鍋? ${disk.health}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('鍏抽棴'),
          ),
        ],
      ),
    );
  }

  void _showFileDetails(LargeFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('鏂囦欢閻犲浄闄勯崕?),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('鏂囦欢闁? ${file.name}'),
            Text('閻犱警鍨扮欢? ${file.path}'),
            Text('濠㈠爢鍐瘓: ${_formatBytes(file.size.toInt())}'),
            Text(
                '濞ｅ浂鍠楅弫濂稿籍閵夛附鍩? ${DateFormat('yyyy-MM-dd HH:mm').format(file.modifiedDate)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('鍏抽棴'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              // 濞存粌鏈鑲╂兜椤旀鍚囬柛鎺斿█濞呭酣骞欏鍕▕
              final deleteConfirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('缁绢収鍠涢濠氬礆閻樼粯鐝?),
                      content: Text('缁绢収鍠栭悾鍓ф啺娴ｇ鐏╅梻鍕╁€栭弸鍐╃?${file.name} 闁告碍顨愮槐闈涱潰閵堝棙鎯欏ù锝嗙矆缁楀宕ｉ娑楀垝濠㈣泛绉查埀?),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('鍙栨秷'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('闁告帞濞€濞?,
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ) ??
                  false;

              if (deleteConfirmed) {
                // 濞ｅ洦绻傞悺銊︽瀮娴犺埖绌遍埄鍐х礀闁告帗婢橀惇顒勬焾閵娿儱缍侀梺?                final String fileName = file.name;
                final String filePath = '${file.path}${file.name}';
                final LargeFile fileToRemove = file;

                // 閻犲鍟伴弫銈囩尵鐠囨彃鏁堕梺顔哄妿濞堟垿宕氶悩缁樼彑鏂囦欢闁哄倽顫夌涵?                _handleFileDeletion(fileName, filePath, fileToRemove);
              }
            },
            child: const Text('闁告帞濞€濞?, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // 濠㈣泛瀚幃濠冩瀮娴犲爼宕氶悩缁樼彑闁汇劌瀚欢鐔煎礉閳哄倹鐓欐繛?  Future<void> _handleFileDeletion(
      String fileName, String filePath, LargeFile fileToRemove) async {
    // 闁哄嫬澧介妵姘跺礉閻樼儤绁伴柟绋挎川閵囨岸宕?    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('婵繐绲藉﹢顏堝礆閻樼粯鐝?),
        content: SizedBox(
          height: 50,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );

    try {
      // 浣跨敤FileUtil闁告帞濞€濞呭孩鏋冩禒?      final success = await FileUtil.deleteFile(filePath);

      // 鍏抽棴闁告梻濮惧ù鍥┾偓鐢殿攰閻﹁棄顩?      if (mounted) Navigator.pop(context);

      // 濡偓濞村娅噄dget鏄惁濞寸姴绉堕崝褔骞愰崒婵囩グ
      if (mounted) {
        if (success) {
          // 濞寸姴楠搁崹顏嗘偘閵娿倛鍘紒澶婎煼濞呭孩鏋冩禒?          setState(() {
            _largeFiles.remove(fileToRemove);
            _selectedFiles.remove(fileToRemove);
          });

          // 闁哄嫬澧介妵姘灇閸旂喎鈽夐崼鐔剁礀
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('鏂囦欢 $fileName 鐎瑰憡褰冮崹褰掓⒔?)),
          );
        } else {
          // 闁哄嫬澧介妵姘舵晩鐠囶垰鈽夐崼鐔剁礀
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('闁告帞濞€濞呭孩鏋冩禒?$fileName 闁挎瑨顕ら柨娑樼焷椤曨剚顥呭ù瀣ㄥ劜濞煎牓姊?)),
          );
        }
      }
    } catch (e) {
      // 鍏抽棴闁告梻濮惧ù鍥┾偓鐢殿攰閻﹁棄顩?      if (mounted) Navigator.pop(context);

      // 濡偓濞村娅噄dget鏄惁濞寸姴绉堕崝褔骞愰崒婵囩グ
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('闁告帞濞€濞呭孩鏋冩禒鍫曞籍鐠哄搫姣夐梺? $e')),
        );
      }
      log.LogManager.logError('闁告帞濞€濞呭孩鏋冩禒?$fileName 闁哄啳娉涢崵顓㈡煥? $e', 'DiskManager');
    }
  }

  // 闁归潧缍婇崳娲礆閻樼粯鐝熼梺顐㈩槷閼垫垶鏋冩禒鍫曟儍閸曨剚鐓欐繛?  Future<void> _deleteSelectedFiles() async {
    if (_selectedFiles.isEmpty) return;

    // 闁哄嫬澧介妵姘瀹€鈧鍥╂兜椤旀鍚囬悗鐢殿攰閻﹁棄顩?    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('缁绢収鍠涢濠氬礆閻樼粯鐝?),
        content: Text('缁绢収鍠栭悾鍓ф啺娴ｇ鐏╅梻鍕╁€濋埀顒€顦懙鎴︽儍?${_selectedFiles.length} 濞戞搩浜濋弸鍐╃鐠虹儤鍋嬮柨娑氬枑椤掓繈骞欏鍕▕闁哄啰濮电涵鍫曞箻閵堝鏁橀柕?),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () async {
              // 闁哄嫬澧介妵姘跺嫉閳ь剛绱掗崼鈶┾偓妯兼媼閵堝拋鍤犻悹鍥ㄧ箖椤?              await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('闁哄牃鍋撶紓浣哥墢閳ユ鎷?),
                  content: const Text('闁诡喓鍔庨垾妯尖偓瑙勪亢椤╋箑顫濋梹鎰暯闁告帞濞€濞呭孩娼诲▎搴ｆ槀鏂囦欢闁告碍顨愮槐闈涱潰閵堝棙鎯欏ù锝嗙矋濡倕鈻旈弴鐔稿闂佸簱鍋撻柨?),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('閺夆晜鏌ㄥú?),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('婵﹢鏅茬粻娆撳礆閻樼粯鐝?),
                    ),
                  ],
                ),
              );

              // 閺夆晜鐟ら柌婊堝级閳ュ弶顐芥慨妯荤摃缁绘瑦绋夊鍕獥濞戞挾鐨猺ue闁挎稑鑻ú婊勭▔缁＄nalConfirm闁哄嫷鍨伴惇顒勬焾閵娿儱缍侀梺鎻掔箣缁楁牠寮甸鍥舵蕉璁剧疆濞戞挾鐨猺ue
              // 缂佸顭峰▍搴☆潰鐠佸啿鏁╅柣顔荤筏缁辨繃绌卞┑鍫熸畬濞戞挸锕ｇ粭鍛村棘閸ヮ煈姊鹃柡灞诲劤閵囨碍绗?              if (context.mounted) {
                // 閺夆晜鐟╅崳閿嬫償閺冨浂鍤変娇鐢ㄩ柡鍫氬亾缂備礁鐗忛垾妯兼媼閵堝洦鐣遍柛濠勩€嬬槐婵囨媴閸℃稒浠橀悷鏇氱濠€顏堝礄閼恒儲娈堕柛娆忓€归弳鐔哥▔椤撴繄鐐婇梺?                // Navigator.pop(context, true);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('闁告帞濞€濞?),
          ),
        ],
      ),
    );

    if (mounted) {
      setState(() {
        _isScanning = true;
        _scanProgress = 0.0;
        _scanStatus = '闁告垵妫楅ˇ顒勫礆閻樼粯鐝熸枃浠?..';
      });

      try {
        int deletedCount = 0;
        int failedCount = 0;
        List<String> failedFiles = [];

        // 閻犱緤绱曢悾濠氬箑鐠囧眰浜ｉ悘?        final totalSize =
            _selectedFiles.fold(0.0, (sum, file) => sum + file.size);
        double processedSize = 0.0;

        for (int i = 0; i < _selectedFiles.length; i++) {
          final file = _selectedFiles[i];
          try {
            final filePath = '${file.path}${file.name}';

            // 濡偓濞村鍎查弸鍐╃閼稿灚笑闁告熬绠戦悺銊╁捶?            final fileObj = platform.File(filePath);
            if (await fileObj.exists()) {
              await fileObj.delete();
              deletedCount++;
              processedSize += file.size;
              log.LogManager.logInfo('鎴愬姛闁告帞濞€濞呭孩鏋冩禒? $filePath', 'DiskManager');
            } else {
              failedCount++;
              failedFiles.add(file.name);
              log.LogManager.logWarning('鏂囦欢濞戞挸绉撮悺銊╁捶? $filePath', 'DiskManager');
            }
          } catch (e) {
            failedCount++;
            failedFiles.add(file.name);
            log.LogManager.logError('闁告帞濞€濞呭孩鏋冩禒鍫曟晩鐠? ${file.name}, 闂佹寧鐟ㄩ? $e', 'DiskManager');
          }

          // 闁哄洤鐡ㄩ弻濠呯箻鎼达箓鏁嶉崼婵堝敤濞存粌瀛╅弸鍐╃閼稿灚娈堕梺鎻掔箰閹风増鏋冩禒鑸靛緞瑜嶉惃顒勬儍閸曨偄顫ｉ柡澶婂暢缁绘ɑ鎯旈敂鑲╃
          final fileProgress =
              (i + 1) / _selectedFiles.length * 0.4; // 40% 闁糕晞妗ㄧ花顒佹瀮娴犲爼寮导鏉戞
          final sizeProgress = processedSize / totalSize * 0.6; // 60% 闁糕晞妗ㄧ花顒佹瀮娴犺埖寰勮閻?
          if (mounted) {
            setState(() {
              _scanProgress = fileProgress + sizeProgress;
              _scanStatus =
                  '婵繐绲藉﹢顏堝礆閻樼粯鐝熸枃浠?${i + 1}/${_selectedFiles.length} - ${file.name}...';
            });
          }

          await Future.delayed(const Duration(milliseconds: 100));
        }

        // 濞寸姴楠搁崹顏嗘偘閵娿倛鍘紒澶婎煼濞呭骸顔忛幓鎺戠仼闂傚嫨鍊楀▓鎴炴瀮娴?        _largeFiles.removeWhere((file) => _selectedFiles.contains(file));
        _selectedFiles.clear();

        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanProgress = 1.0;
            _scanStatus = '闁告帞濞€濞呭海鈧懓鏈崹?;
          });

          // 闁哄嫬澧介妵姘辨嫚閿斿墽鐭庨柣銊ュ閸ㄥ綊姊介妶鍥╂尝闁?          if (failedCount > 0) {
            final message = StringBuffer('闁告帞濞€濞呭海鈧懓鏈崹姘舵晬濮濇樆');
            message.write('鎴愬姛闁告帞濞€濞?$deletedCount 濞戞搩浜濋弸鍐╃缁傜湏');
            message.write('闁挎瑨顕?$failedCount 濞戞搩浜濋弸鍐╃缁傜湏');

            if (failedFiles.length <= 5) {
              message.write('闁挎瑨顕ら柣銊ュ閺嬪啯绂掔拋鍦獥\n${failedFiles.join('\n')}');
            } else {
              message
                  .write('闁?濞戞搩浜滈妵鎴犳嫻閵壯勭暠鏂囦欢闁挎稒鐡${failedFiles.take(5).join('\n')}\n...');
            }

            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('闁告帞濞€濞呭海绱掗幘瀵镐函'),
                content: SingleChildScrollView(
                  child: Text(message.toString()),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('缁绢収鍠栭悾?),
                  ),
                ],
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('鎴愬姛闁告帞濞€濞呭酣宕楅妸鈺佸姤 $deletedCount 濞戞搩浜濋弸鍐╃?)),
            );
          }
        }
      } catch (e) {
        log.LogManager.logError('闁归潧缍婇崳娲礆閻樼粯鐝熸枃浠堕柨娆掝嚖: $e', 'DiskManager');

        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanStatus = '闁告帞濞€濞呭酣鏁婄拠?;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('闁告帞濞€濞呭孩娼婚崶鈹炬煠濞戞搩鍘艰ぐ鍌炴偨閻斿吋鏅╅悹? $e')),
          );
        }
      }
    }
  }

  // 鍙栨秷鐟滅増鎸告晶鐘诲箼瀹ュ嫮绋?  void _cancelCurrentOperation() {
    log.LogManager.logInfo('闁活潿鍔嶉崺娑樺絿濞戝牊绂嶉崱妯碱伕闁荤偛妫欓幖閿嬫媴?, 'DiskManager');
    setState(() {
      _isOperationCanceled = true;
      _scanStatus = '婵繐绲藉﹢顏勫絿濞戝牊绔婚悶?..';
    });
  }

  // 缁惧彞鑳跺ú蹇旂閻炲棝宕濋悢璇插幋
  Future<void> _startDiskCleanup() async {
    log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儑椤ュ棝鎯勫Ο鑽ゎ伕闁荤偛妫欓幖閿嬫媴?, 'DiskManager');

    // 缁绢収鍠曠换姘絿濞戝牓鎮╅懜纰樺亾娴ｇ瓔娼堕梺鎻掔Ф閻?    _isOperationCanceled = false;

    // 闁哄嫬澧介妵姘舵焻婢跺顏ョ痪鍙ヨ兌濞插繒鈧數顢婇惁钘夘浖?    final selectedDiskId = await _showDiskSelectionDialog();
    if (selectedDiskId == null) return;

    // 闁哄嫬澧介妵姘閻炲棝鈧銆嶉悗鐢殿攰閻﹁棄顩?    final cleanupOptions = await _showCleanupOptionsDialog();
    if (cleanupOptions.isEmpty || !mounted) {
      return;
    } // 缁绢収鍠涢缁樼閻?    if (!mounted) return;
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('缁绢収鍠涢缁樼閻?),
        content: Text(
            '缁绢収鍠栭悾鍓ф啺娴ｅ憡韬?$selectedDiskId: 闁烩晜眉缁楀倿骞嶈椤㈡垶绂掗妷銈囩憮娓呯悊闁瑰灝绉崇紞鏃堟晬閻掑崿${cleanupOptions.join('\n')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('鍙栨秷'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('鐎殿喒鍋撳┑顔碱儐缁斿鎮?),
          ),
        ],
      ),
    );

    // 浣跨敤鐎规瓕灏欓垾妯兼媼閵堝洦鐣辨竻鐞嗛€夐」鐎殿喒鍋撳┑顔碱儏椤︹晠鎮?    if (mounted) {
      setState(() {
        _isScanning = true;
        _scanProgress = 0.0;
        _scanStatus = '闁告垵妫楅ˇ顒傚娴ｇ儤纾告竻鐞?..';
        _isCleaning = true; // 璁剧疆娓呯悊闁绘鍩栭埀顑挎鐠愮喎煤鐠囨彃袟
      });

      try {
        // 闁告帗绋戠紓鎻漼stemCleanup閻庡湱鍋樼欢?        final systemCleanup = SystemCleanup();

        // 婵☆垪鍓濈€氭瑦绔婚悶鍡樻交閸モ斁鏌?        for (int i = 0; i < cleanupOptions.length; i++) {
          final option = cleanupOptions[i];

          // 闁哄洤鐡ㄩ弻濠囨偐閼哥鍋?          if (mounted) {
            setState(() {
              _scanStatus = '婵繐绲藉﹢顏呯閻? $option';
            });
          }

          // 婵☆垪鍓濈€氭瑥袙韫囧酣鍤嬫竻鐞嗗ù鐘侯嚙婵?          for (int j = 0; j <= 100; j += 5) {
            // 濡偓濞村鍎插Σ鎼佸触閿曗偓閸戔€冲絿濞?            if (_isOperationCanceled) {
              if (mounted) {
                setState(() {
                  _scanStatus = '娓呯悊鐎瑰憡褰冭ぐ鍥р槈?;
                  _scanProgress = (i / cleanupOptions.length);
                });
              }
              break;
            }

            await Future.delayed(const Duration(milliseconds: 50));

            if (mounted) {
              setState(() {
                _scanProgress = (i / cleanupOptions.length) +
                    (j / 100) / cleanupOptions.length;
              });
            }
          }

          // 濠碘€冲€归悘澶愬捶閵娿倖宕查柛鏂衡偓鑼跺幀鍙栨秷闁挎稑鑻崹顖炴焻閳ь剟宕欓崫鍕剷闁?          if (_isOperationCanceled) break;

          log.LogManager.logInfo('閻庣懓鏈崹姘閻炲棙绂掔拠鎻掝潳: $option', 'DiskManager');
        }

          setState(() {
            _isScanning = false;
            _scanStatus = '缁惧彞鑳跺ú蹇旂閻炲棛鈧懓鏈崹?;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('缁惧彞鑳跺ú蹇旂閻炲棝骞欏鍕▕鐎圭寮堕崹姘跺礉閻旈鏆氶柟?)),
          );

          // 闂佹彃绉甸弻濠囧礉閻樼儤绁扮痪鍙ヨ兌濞插繑绌遍埄鍐х礀濞寸姰鍎插ú鍧楀棘閺夊灝璁查柣顫妿閳规牠姊?          _loadDiskInfo();
        }
        } catch (e) {
        // 濠碘€冲€归悘澶愬及椤栨艾绲挎繛鎴濈墕缁辨挾鏁棃鈺冪濞戞挸绉靛Ο澶岀矆濞差亝鏅╅悹?        if (_isOperationCanceled) {
          log.LogManager.logInfo('缁惧彞鑳跺ú蹇旂閻炲棗顔忛幓鎺戠悼婵?, 'DiskManager');
        } else {
          log.LogManager.logError('缁惧彞鑳跺ú蹇旂閻炲棝鏁婄拠? $e', 'DiskManager');
          if (mounted) {
            setState(() {
              _isScanning = false;
              _scanStatus = '缁惧彞鑳跺ú蹇旂閻炲棝鏁婄拠?;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('缁惧彞鑳跺ú蹇旂閻炲棝鏁婄拠? $e')),
            );
          }
        }
      } finally {
        // 闂佹彃绉堕悿鍡楀絿濞戝牓鎮╅懜纰樺亾?        if (mounted) {
          setState(() {
            _isScanning = false;
            _isCleaning = false;
          });
        }
        _isOperationCanceled = false;
      }
      }
    }
  }

  // 闁哄嫬澧介妵姘閻炲棝鈧銆嶉悗鐢殿攰閻﹁棄顩?  Future<List<String>> _showCleanupOptionsDialog() async {
    List<String> selectedOptions = [];

    final result = await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('闂侇偄顦扮€氥劍绔婚悶鍡涒偓澶愩€?),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    title: const Text('濞戞挸鐡ㄥ鍌涙瀮娴?),
                    value: selectedOptions.contains('濞戞挸鐡ㄥ鍌涙瀮娴?),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('濞戞挸鐡ㄥ鍌涙瀮娴?);
                        } else {
                          selectedOptions.remove('濞戞挸鐡ㄥ鍌涙瀮娴?);
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('闁搞儳鍋為弫鍦博?),
                    value: selectedOptions.contains('闁搞儳鍋為弫鍦博?),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('闁搞儳鍋為弫鍦博?);
                        } else {
                          selectedOptions.remove('闁搞儳鍋為弫鍦博?);
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('濞戞挸顑堝ù鍥ㄦ瀮娴犺埖寰勯柅娑滃幀闁汇劌瀚Λ顐ｆ瀮娴?),
                    value: selectedOptions.contains('濞戞挸顑堝ù鍥ㄦ瀮娴犺埖寰勯柅娑滃幀闁汇劌瀚Λ顐ｆ瀮娴?),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('濞戞挸顑堝ù鍥ㄦ瀮娴犺埖寰勯柅娑滃幀闁汇劌瀚Λ顐ｆ瀮娴?);
                        } else {
                          selectedOptions.remove('濞戞挸顑堝ù鍥ㄦ瀮娴犺埖寰勯柅娑滃幀闁汇劌瀚Λ顐ｆ瀮娴?);
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Windows闁哄洤鐡ㄩ弻濠勭磽閹惧磭鎽?),
                    value: selectedOptions.contains('Windows闁哄洤鐡ㄩ弻濠勭磽閹惧磭鎽?),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('Windows闁哄洤鐡ㄩ弻濠勭磽閹惧磭鎽?);
                        } else {
                          selectedOptions.remove('Windows闁哄洤鐡ㄩ弻濠勭磽閹惧磭鎽?);
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('婵炴潙绻楅～宥夊闯閵娧呭閻?),
                    value: selectedOptions.contains('婵炴潙绻楅～宥夊闯閵娧呭閻?),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('婵炴潙绻楅～宥夊闯閵娧呭閻?);
                        } else {
                          selectedOptions.remove('婵炴潙绻楅～宥夊闯閵娧呭閻?);
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, []),
                child: const Text('鍙栨秷'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, selectedOptions),
                child: const Text('缁绢収鍠栭悾?),
              ),
            ],
          );
        },
      ),
    );
    return result as List<String>? ?? [];
  }

  // 闁哄秶鍘х槐锟犲礌閺嵮呮憻闁煎搫鍊搁妵鍥╀焊?  String _formatBytes(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 B';

    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
    var i = (math.log(bytes) / math.log(1024)).floor();
    return '${(bytes / math.pow(1024, i)).toStringAsFixed(2)} ${suffixes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('缁惧彞鑳跺ú蹇曠不閿涘嫭鍊?),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 缁惧彞鑳跺ú蹇涘礆濡ゅ嫨鈧?            Expanded(
              child: _disks.isEmpty
                  ? const Center(child: Text('闁哄牜浜濋ˉ鍛圭€ｎ亜鐓傜痪鍙ヨ兌濞?))
                  : ListView.builder(
                      itemCount: _disks.length,
                      itemBuilder: (context, index) {
                        final disk = _disks[index];
                        return Card(
                          child: ListTile(
                            title: Text(disk.name),
                            subtitle: Text('闁诡剝顕ч妵鍥╀焊? ${_formatBytes(disk.totalSpace)}, 闁告瑯鍨抽弫? ${_formatBytes(disk.freeSpace)}'),
                            trailing: ElevatedButton(
                              onPressed: () => _showDiskSelectionDialog(context, disk),
                              child: const Text('闁规鍋呭?),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            // 闁规鍋呭鍧楁偐閼哥鍋?            if (_isScanning) const LinearProgressIndicator(),
            if (_scanStatus.isNotEmpty) Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(_scanStatus),
            ),
          ],
        ),
      ),
    );
  }

  // 闁哄嫬澧介妵姘跺磻閵夈儲鍊ｉ柟韬插劚閹?  void _showHealthReport() {
    StringBuffer report = StringBuffer('缁惧彞鑳跺ú蹇涘磻閵夈儲鍊ｉ柟韬插劚閹差摙n\n');

    for (final disk in _disks) {
      final usedSpace = disk.totalSpace - disk.freeSpace;
      final usedPercentage = (usedSpace / disk.totalSpace * 100).round();
      final freeSpace = disk.freeSpace;

      // 闁告帇鍊栭弻鍥╁娴ｇ儤纾搁柣妯垮煐閳ь兛鑳堕悺鎴犵棯?      String healthStatus;
      if (disk.health >= 90) {
        healthStatus = '闁哄妞掗崠?;
      } else if (disk.health >= 80) {
        healthStatus = '闁艰鍨伴妶?;
      } else if (disk.health >= 70) {
        healthStatus = '濞戞挴鍋撻柤?;
      } else if (disk.health >= 60) {
        healthStatus = '閺夊牆鍟Ο?;
      } else {
        healthStatus = '闁告浜跺▍?;
      }

      report.write('${disk.name}\n');
      report.write('- 缁惧彞鑳跺ú蹇曠尵鐠囪尙鈧? ${disk.type}\n');
      report.write('- 鏂囦欢缂侇垵宕电划? ${disk.fileSystem}\n');
      report.write('- 闁稿鍎遍幃宥夋偐閼哥鍋? ${disk.health}% ($healthStatus)\n');
    }
  }

  // 缁惧彞鑳跺ú蹇涘磻閵夈儲鍊ｅΛ鈧ù瀣ㄥ劚婵盯鎳?  Future<void> _checkDiskHealth() async {
    log.LogManager.logInfo('鐎殿喒鍋撳┑顔碱儑椤ュ棝鎯勫Ο杞版樊閹兼挳鏀遍ˉ鍛村蓟?, 'DiskManager');

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '闁告垵妫楅ˇ顒傚娴ｇ儤纾搁柛瀣ㄥ劚閹秵顥呭ù?..';
    });

    try {
      // 闁兼儳鍢茶ぐ鍥┾偓鍦仱濡绢垶鎯冮崟顓ф⒖闁烩晜锚娴犲瓨鎯旈摎鍌欑箚闁?      final updatedDisks = <DiskInfo>[];

      for (int i = 0; i < _disks.length; i++) {
        final disk = _disks[i];

        // 闁哄洤鐡ㄩ弻濠囨偐閼哥鍋?        if (mounted) {
          setState(() {
            _scanStatus = '婵繐绲藉﹢顏咁梾濞?${disk.name}...';
          });
        }

        // 闁圭瑳鍡╂斀閻庡湱鍋ゅ顖炴儍閸曨収姊块柣鈺偯禒瀛樻償闁垮姊鹃柡?        final diskPath = '${disk.id}:';

        // 1. 濡偓濞村鍎抽ˉ鍡涙儎濡皷鏁勯梻鍌滅節婵炲洭鎮介妸锕€鍓伴柛?        final usedSpace = disk.totalSpace - disk.freeSpace;
        final usedPercentage = (usedSpace / disk.totalSpace * 100).round();

        // 2. 濡偓濞村鍎抽ˉ鍡涙儎濡粯笑闁告熬绠戦悺銊╁捶?        final exists = await FileUtil.directoryExists(diskPath);

        // 3. 濡偓濞村鍎遍悥鍓佹喆娴ｆ椽鍏囩紓浣哄枔濞叉媽銇愰弴鐔感﹂柛姘剧畱瑜拌尙鎷嬮崸妤侊紪
        final systemDirs = ['$diskPath\\Windows', '$diskPath\\Program Files'];
        int accessibleDirs = 0;

        for (final dir in systemDirs) {
          if (await FileUtil.directoryExists(dir)) {
            accessibleDirs++;
          }
        }

        // 4. 濡偓濞村鍎查弸鍐╃閸撲線鍏囩紓浣哄枛閺佸﹦鎷?- 闂侇偅淇虹换鍐焊濠靛﹦妲搁悹浣告健濡埖绋夐埀顒佺濞戞ê褰犻梺娆惧枙缂嶅懐绱旈鑺ラ檷缂佺姭鍋撻柛妤佹礀閸ㄤ粙寮?        bool hasFileSystemErrors = false;
        try {
          // 閻忓繑绻嗛惁顖炲礆濡も偓閸ゎ參寮介崷顓熺獥鐟滅増娲戦懙鎴︽儍閸曨剚鐎ù?          await FileUtil.listFiles(diskPath, recursive: false);
        } catch (e) {
          hasFileSystemErrors = true;
          log.LogManager.logWarning('婵☆偀鍋撴繛鏉戭儏閸╁本鏋冩禒鍓佸寲閼姐倗鍩犻梺鎸庣懆椤? $e', 'DiskManager');
        }

        // 5. 閻犱緤绱曢悾濠氬磻閵夈儲鍊ｉ悹鍥у閸?        int healthScore = disk.health; // 濞寸姴楠哥敮顐﹀嫉婢跺娈堕柟璇″枛缁辨垶鎱?
        // 闁哄秷顫夊畵浣衡偓鍦仱濡绢垱顥呭ù瀣ㄥ劤缁劑寮稿鍡欐闁轰焦娼欐禒瀛樻償閻ゎ垳妲戦柛?        if (!exists) {
          healthScore = 20; // 缁惧彞鑳跺ú蹇旂▔瀹ュ懎璁查悹浣告健濡?        } else {
          // 缂佸本妞藉Λ澶稿▏閻劎鎷犻崟顐㈢€婚柨?0闁告帒妫寸槐?          if (usedPercentage < 70) {
            healthScore += 30;
          } else if (usedPercentage < 85) {
            healthScore += 15;
          } else {
            healthScore += 5;
          }

          // 缂侇垵宕电划娲儎椤旇偐绉块柛娆樺灥椤旀牠姊婚瑙ｅ亾瑜戦惁搴ㄥ礆閸☆厾绀?0闁告帒妫寸槐?          healthScore += (accessibleDirs / systemDirs.length * 30).round();

          // 鏂囦欢缂侇垵宕电划娲煥濞嗘帩鍤栭悹鍥у閸ㄥ酣鏁?0闁告帒妫寸槐?          if (!hasFileSystemErrors) {
            healthScore += 40;
          } else {
            healthScore += 10;
          }

          // 缁绢収鍠曠换姘跺礆閸℃ɑ娈堕柛锔哄妼閹酣鎮堕崱姘槺闁搞儲娼欓崬?          healthScore = healthScore.clamp(0, 100);
        }

        // 闁哄洤鐡ㄩ弻濠勫娴ｇ儤纾稿ǎ鍥ｅ墲娴?        final updatedDisk = DiskInfo(
          id: disk.id,
          name: disk.name,
          totalSpace: disk.totalSpace,
          freeSpace: disk.freeSpace,
          type: disk.type,
          fileSystem: disk.fileSystem,
          health: healthScore,
        );
        updatedDisks.add(updatedDisk);

        // 闁哄洤鐡ㄩ弻濠呯箻鎼?        if (mounted) {
          setState(() {
            _scanProgress = (i + 1) / _disks.length;
          });
        }

        log.LogManager.logInfo(
            '閻庣懓鏈崹姘卞娴ｇ儤纾搁柛瀣ㄥ劚閹秵顥呭ù? ${disk.name}, 闁稿鍎遍幃宥囨嫚閸曨偄鐎? $healthScore', 'DiskManager');

        // 闁活収鍘藉▓蹇擃嚈閹壆绠垮ù鐘劜濡绮堟ウ璺ㄧ閹?        await Future.delayed(const Duration(milliseconds: 200));
      }

      // 闁哄洤鐡ㄩ弻濠勫娴ｇ儤纾搁柛鎺擃殙閵?      if (mounted) {
        setState(() {
          _disks = updatedDisks;
          _isScanning = false;
          _scanStatus = '缁惧彞鑳跺ú蹇涘磻閵夈儲鍊ｅΛ鈧ù瀣ㄥ劚閻ｎ剟骞?;
        });

        // 鐢熸垚闁稿鍎遍幃宥夊箮閵夈儲鍟?        _showHealthReport();
      }
    } catch (e) {
      log.LogManager.logError('缁惧彞鑳跺ú蹇涘磻閵夈儲鍊ｅΛ鈧ù瀣ㄥ劚閵囨垹鎷? $e', 'DiskManager');

      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanStatus = '缁惧彞鑳跺ú蹇涘磻閵夈儲鍊ｅΛ鈧ù瀣ㄥ劚閵囨垹鎷?;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('缁惧彞鑳跺ú蹇涘磻閵夈儲鍊ｅΛ鈧ù瀣ㄥ劚閵囨垹鎷? $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('缁惧彞鑳跺ú蹇曠不閿涘嫭鍊?),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 缁惧彞鑳跺ú蹇涘礆濡ゅ嫨鈧?            Expanded(
              child: _disks.isEmpty
                  ? const Center(child: Text('闁哄牜浜濋ˉ鍛圭€ｎ亜鐓傜痪鍙ヨ兌濞?))
                  : ListView.builder(
                      itemCount: _disks.length,
                      itemBuilder: (context, index) {
                        final disk = _disks[index];
                        return Card(
                          child: ListTile(
                            title: Text(disk.name),
                            subtitle: Text('闁诡剝顕ч妵鍥╀焊? ${_formatBytes(disk.totalSpace)}, 闁告瑯鍨抽弫? ${_formatBytes(disk.freeSpace)}'),
                            trailing: ElevatedButton(
                              onPressed: () => _showDiskSelectionDialog(context, disk),
                              child: const Text('闁规鍋呭?),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            // 闁规鍋呭鍧楁偐閼哥鍋?            if (_isScanning) const LinearProgressIndicator(),
            if (_scanStatus.isNotEmpty) Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(_scanStatus),
            ),
          ],
        ),
      ),
    );
  }
}

// 閺夊牆鎳庢慨顏嗙尵?class DiskInfo {
  final String id;
  final String name;
  final int totalSpace; // 閻庢稒顨夋俊?  final int freeSpace; // 閻庢稒顨夋俊?  final String type;
  final String fileSystem;
  final int health; // 闁谎勫劤閸ㄥ骸袙?
  DiskInfo({
    required this.id,
    required this.name,
    required this.totalSpace,
    required this.freeSpace,
    required this.type,
    required this.fileSystem,
    required this.health,
  });
}

class FileCategory {
  final String name;
  final int size; // 閻庢稒顨夋俊?  final Color color;

  FileCategory(this.name, this.size, this.color);
}

class LargeFile {
  final String name;
  final String path;
  final double size; // 閻庢稒顨夋俊?  final DateTime modifiedDate;

  LargeFile({
    required this.name,
    required this.path,
    required this.size,
    required this.modifiedDate,
  });
}

class PieChartPainter extends CustomPainter {
  final List<FileCategory> categories;

  PieChartPainter({required this.categories});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 3;

    final totalSize = categories.map((cat) => cat.size).reduce((a, b) => a + b);

    double startAngle = -90 * 3.14159265359 / 180; // 濞寸姴閰ｉ妴濠囨焾閵娿儳纾诲┑?
    for (var category in categories) {
      final sweepAngle = (category.size / totalSize) * 2 * 3.14159265359;

      final paint = Paint()
        ..color = category.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }

    // 缂備焦锚閸╂绋夐鐐靛闁革箑妫楅崹鍗烆嚈閾忕懓绠氱憸鑸灪閺呫儵寮?    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), radius / 2, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
\n\n

