import 'dart:core';
import 'package:intl/intl.dart';

/// 閺冦儲婀￠弮鍫曟？瀹搞儱鍙跨猾?class DateTimeUtil {
  /// 閺嶇厧绱￠崠鏍ㄦ）閺堢喐妞傞梻缈犺礋鐎涙顑佹稉?  static String formatDateTime(DateTime dateTime, {String format = 'yyyy-MM-dd HH:mm:ss'}) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');

    return format
        .replaceAll('yyyy', year)
        .replaceAll('MM', month)
        .replaceAll('dd', day)
        .replaceAll('HH', hour)
        .replaceAll('mm', minute)
        .replaceAll('ss', second);
  }

  /// 閺嶇厧绱￠崠鏍ㄦ闂傛挳妫块梾鏂捐礋閸欘垵顕扮€涙顑佹稉?  static String formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    final List<String> parts = [];

    if (days > 0) parts.add('${days}婢?);
    if (hours > 0) parts.add('${hours}鐏忓繑妞?);
    if (minutes > 0) parts.add('${minutes}閸掑棝鎸?);
    if (seconds > 0) parts.add('${seconds}缁?);

    return parts.isNotEmpty ? parts.join(' ') : '0缁?;
  }

  /// 閼惧嘲褰囬惄绋款嚠閺冨爼妫块幓蹇氬牚
  static String getRelativeTimeDescription(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return '閸掓艾鍨?;
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}閸掑棝鎸撻崜?;
    } else if (difference.inHours < 24) {
      return '${difference.inHours}鐏忓繑妞傞崜?;
    } else if (difference.inDays < 30) {
      return '${difference.inDays}婢垛晛澧?;
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).round()}娑擃亝婀€閸?;
    } else {
      return '${(difference.inDays / 365).round()}楠炴潙澧?;
    }
  }

  /// 鐠侊紕鐣绘稉銈勯嚋閺冦儲婀℃稊瀣？閻ㄥ嫬銇夐弫?  static int getDaysBetween(DateTime startDate, DateTime endDate) {
    return endDate.difference(startDate).inDays;
  }

  /// 閼惧嘲褰囬張顒€鎳嗛惃鍕磻婵妫╅張鐕傜礄閸涖劋绔撮敍?  static DateTime getWeekStartDate([DateTime? date]) {
    final currentDate = date ?? DateTime.now();
    final dayOfWeek = currentDate.weekday - 1; // 0鐞涖劎銇氶崨銊ょ
    return currentDate.subtract(Duration(days: dayOfWeek));
  }

  /// 閼惧嘲褰囬張顒佹箑閻ㄥ嫬绱戞慨瀣）閺?  static DateTime getMonthStartDate([DateTime? date]) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, currentDate.month, 1);
  }

  /// 閼惧嘲褰囨禒濠傚嬀閻ㄥ嫬绱戞慨瀣）閺?  static DateTime getYearStartDate([DateTime? date]) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, 1, 1);
  }

  /// 閸掋倖鏌囨槸鍚﹂弰顖欑矕婢?  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  /// 閸掋倖鏌囨槸鍚﹂弰顖涙拱閸?  static bool isThisWeek(DateTime dateTime) {
    final weekStart = getWeekStartDate();
    final weekEnd = weekStart
        .add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
    return dateTime.isAfter(weekStart) && dateTime.isBefore(weekEnd);
  }

  /// 閸掋倖鏌囨槸鍚﹂弰顖涙拱閺?  static bool isThisMonth(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year && dateTime.month == now.month;
  }

  /// 鐏忓棛顫楁潪顒佸床娑撳搫鐨弮?閸掑棝鎸?缁夋帗鐗稿蹇撶摟缁楋缚瑕?  static String formatSeconds(int seconds) {
    final hours = (seconds / 3600).floor();
    final minutes = ((seconds % 3600) / 60).floor();
    final remainingSeconds = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
    }
  }

  /// 閼惧嘲褰囨稉瀣╃娑擃亝澧界悰灞炬闂傝揪绱欓弮褏澧楅張顒婄礆
  static DateTime getNextExecutionTime(DateTime lastExecution, int intervalDays) {
    return lastExecution.add(Duration(days: intervalDays));
  }

  /// 閺嶇厧绱￠崠鏍ㄦ）閺堢喍璐熺€涙顑佹稉?  static String formatDate(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'yyyy-MM-dd');
  }

  /// 閺嶇厧绱￠崠鏍ㄦ闂傜繝璐熺€涙顑佹稉?  static String formatTime(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'HH:mm:ss');
  }

  /// 閺嶇厧绱￠崠鏍ㄦ闂傜繝璐熺亸蹇旀閸滃苯鍨庨柦?  static String formatHourMinute(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'HH:mm');
  }

  /// 鐠侊紕鐣绘稉瀣╃濞嗏剝澧界悰灞炬闂傝揪绱欑€规碍妞傛禒璇插娑撴挾鏁ら敍?  static DateTime calculateNextRunTime(DateTime lastRunTime, String frequency, {int customIntervalMinutes = 60}) {
    DateTime nextRun = lastRunTime;
    
    switch (frequency) {
      case 'once':
        // 娑撯偓濞嗏剝鈧傛崲閸斺€茬瑝闂団偓鐟曚浇顓哥粻妞剧瑓濞喡ょ箥鐞涘本妞傞梻?        return nextRun;
      case 'daily':
        nextRun = nextRun.add(const Duration(days: 1));
        break;
      case 'weekly':
        nextRun = nextRun.add(const Duration(days: 7));
        break;
      case 'monthly':
        // 缁犫偓閸楁洖鐤勯悳甯窗婵″倹鐏夋稉瀣╅嚋閺堝牆銇夐弫棰佺瑝鐡掔绱濋崚娆忓絿閺堝牆绨?        int newMonth = nextRun.month + 1;
        int newYear = nextRun.year;
        if (newMonth > 12) {
          newMonth = 1;
          newYear++;
        }
        
        int daysInNewMonth = DateTime(newYear, newMonth + 1, 0).day;
        int day = nextRun.day > daysInNewMonth ? daysInNewMonth : nextRun.day;
        
        nextRun = DateTime(newYear, newMonth, day, nextRun.hour, nextRun.minute);
        break;
      case 'custom':
        nextRun = nextRun.add(Duration(minutes: customIntervalMinutes));
        break;
      default:
        throw ArgumentError('娑撳秵鏁幐浣烘畱妫版垹宸肩猾璇茬€? $frequency');
    }
    
    return nextRun;
  }

  /// 妫€娴嬨儰鎹㈤崝鈩冩Ц閸氾箓娓剁憰浣虹彌閸楄櫕澧界悰?  static bool shouldExecuteNow(DateTime scheduledTime, {int graceMinutes = 5}) {
    final now = DateTime.now();
    final gracePeriod = Duration(minutes: graceMinutes);
    
    // 婵″倹鐏夎ぐ鎾冲閺冨爼妫块崷銊吀閸掓帗妞傞梻缈犵閸氬函绱濋獮鏈电瑬閸︺劌顔旈梽鎰埂閸愬拑绱濈拋銈勮礋鎼存棁顕氶幍褑顢?    return now.isAfter(scheduledTime) && now.difference(scheduledTime).inMinutes <= graceMinutes;
  }

  /// 閼惧嘲褰囬惄绋款嚠閺冨爼妫块幓蹇氬牚閿涘牊鏁幐浣规弓閺夈儲妞傞梻杈剧礆
  static String getTaskRelativeTimeDescription(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.isNegative) {
      // 閺堫亝娼甸弮鍫曟？
      final absDifference = difference.abs();
      
      if (absDifference.inMinutes < 1) {
        return '閸楀啿鐨?;
      } else if (absDifference.inMinutes < 60) {
        return '${absDifference.inMinutes}閸掑棝鎸撻崥?;
      } else if (absDifference.inHours < 24) {
        return '${absDifference.inHours}鐏忓繑妞傞崥?;
      } else if (absDifference.inDays < 7) {
        return '${absDifference.inDays}婢垛晛鎮?;
      } else {
        return formatDate(dateTime);
      }
    } else {
      // 鏉╁洤骞撻弮鍫曟？
      if (difference.inMinutes < 1) {
        return '閸掓艾鍨?;
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}閸掑棝鎸撻崜?;
      } else if (difference.inHours < 24) {
        return '${difference.inHours}鐏忓繑妞傞崜?;
      } else if (difference.inDays < 7) {
        return '${difference.inDays}婢垛晛澧?;
      } else {
        return formatDate(dateTime);
      }
    }
  }

  /// 鐏忓棗鍨庨柦鐔绘祮閹诡澀璐熼崣顖濐嚢閻ㄥ嫭妞傞梻鎾？闂呮梹寮挎潻?  static String minutesToIntervalDescription(int minutes) {
    if (minutes < 60) {
      return '$minutes閸掑棝鎸?;
    } else if (minutes < 1440) { // 24鐏忓繑妞?      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes > 0) {
        return '$hours鐏忓繑妞?remainingMinutes閸掑棝鎸?;
      }
      return '$hours鐏忓繑妞?;
    } else {
      final days = minutes ~/ 1440;
      final remainingHours = (minutes % 1440) ~/ 60;
      if (remainingHours > 0) {
        return '$days婢?remainingHours鐏忓繑妞?;
      }
      return '$days婢?;
    }
  }

  /// 閼惧嘲褰囨稉鈧崨銊よ厬閻ㄥ嫭妲﹂張鐔峰殤
  static String getWeekdayName(DateTime dateTime, {bool short = false}) {
    const Map<int, String> weekdays = {
      1: '閺勭喐婀℃稉鈧?,
      2: '閺勭喐婀℃禍?,
      3: '閺勭喐婀℃稉?,
      4: '閺勭喐婀￠崶?,
      5: '閺勭喐婀℃禍?,
      6: '閺勭喐婀￠崗?,
      7: '閺勭喐婀￠弮?,
    };
    
    const Map<int, String> shortWeekdays = {
      1: '閸涖劋绔?,
      2: '閸涖劋绨?,
      3: '閸涖劋绗?,
      4: '閸涖劌娲?,
      5: '閸涖劋绨?,
      6: '閸涖劌鍙?,
      7: '閸涖劍妫?,
    };
    
    return short ? shortWeekdays[dateTime.weekday]! : weekdays[dateTime.weekday]!;
  }

  /// 閼惧嘲褰囬張鍫滃敜閸氬秶袨
  static String getMonthName(int month, {bool short = false}) {
    const Map<int, String> months = {
      1: '娑撯偓閺?,
      2: '娴滃本婀€',
      3: '娑撳婀€',
      4: '閸ユ稒婀€',
      5: '娴滄梹婀€',
      6: '閸忣厽婀€',
      7: '娑撳啯婀€',
      8: '閸忣偅婀€',
      9: '娑旀繃婀€',
      10: '閸椾焦婀€',
      11: '閸椾椒绔撮張?,
      12: '閸椾椒绨╅張?,
    };
    
    const Map<int, String> shortMonths = {
      1: '1閺?,
      2: '2閺?,
      3: '3閺?,
      4: '4閺?,
      5: '5閺?,
      6: '6閺?,
      7: '7閺?,
      8: '8閺?,
      9: '9閺?,
      10: '10閺?,
      11: '11閺?,
      12: '12閺?,
    };
    
    return short ? shortMonths[month]! : months[month]!;
  }

  /// 鐟欙絾鐎介弮銉︽埂閺冨爼妫跨€涙顑佹稉?  static DateTime? parseDateTime(String dateTimeStr, {String format = 'yyyy-MM-dd HH:mm:ss'}) {
    try {
      final DateFormat formatter = DateFormat(format);
      return formatter.parse(dateTimeStr);
    } catch (e) {
      // 婵″倹鐏塱ntl閸栧懓袙閺嬫劕銇戠拹銉礉鐏忔繆鐦娇鐢ㄩ懛顏勭暰娑斿袙閺?      try {
        // 缁犫偓閸楁洜娈憏yyy-MM-dd HH:mm:ss閺嶇厧绱＄憴锝嗙€?        if (format == 'yyyy-MM-dd HH:mm:ss') {
          final parts = dateTimeStr.split(RegExp(r'[-: .]'));
          if (parts.length >= 6) {
            return DateTime(
              int.parse(parts[0]),
              int.parse(parts[1]),
              int.parse(parts[2]),
              int.parse(parts[3]),
              int.parse(parts[4]),
              parts.length > 5 ? int.parse(parts[5]) : 0,
            );
          }
        }
      } catch (e2) {
        // 闁棄銇戠拹銉ょ啊鏉╂柨娲杗ull
      }
      return null;
    }
  }

  /// 閼惧嘲褰囨禒濠傘亯閻ㄥ嫬绱戞慨瀣闂傝揪绱?0:00:00閿?  static DateTime getTodayStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 0, 0, 0);
  }

  /// 閼惧嘲褰囨禒濠傘亯閻ㄥ嫮绮ㄩ弶鐔告闂傝揪绱?3:59:59閿?  static DateTime getTodayEnd() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  /// 閸掋倖鏌囨槸鍚﹂弰顖氭倱娑撯偓婢?  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && 
           date1.month == date2.month && 
           date1.day == date2.day;
  }

  /// 鐠侊紕鐣婚幍褑顢戦弮鍫曟？瀹割噯绱欏В顐ゎ潡閿?  static int calculateExecutionTime(DateTime startTime, DateTime endTime) {
    return endTime.difference(startTime).inMilliseconds;
  }

  /// 鐢熸垚閹笛嗩攽閺冨爼妫跨紒鐔活吀閺傚洦婀?  static String generateExecutionTimeText(int milliseconds) {
    if (milliseconds < 1000) {
      return '$milliseconds ms';
    } else if (milliseconds < 60000) {
      final seconds = (milliseconds / 1000).toStringAsFixed(2);
      return '$seconds s';
    } else {
      final minutes = (milliseconds / 60000).toStringAsFixed(2);
      return '$minutes m';
    }
  }
}\n\n

