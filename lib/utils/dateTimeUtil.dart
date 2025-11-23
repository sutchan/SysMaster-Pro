/// 文件名: dateTimeUtil.dart
/// 版本号: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 日期时间工具类，提供日期格式化、时间计算等功能。
import 'dart:core';
import 'package:intl/intl.dart';

/// 日期时间工具类
/// 
/// 提供日期格式化、时间计算、相对时间描述等功能，
/// 用于处理应用程序中的各种日期时间操作。
class DateTimeUtil {
  /// 使用指定格式格式化日期时间
  ///
  /// [dateTime] 要格式化的日期时间对象
  /// [format] 格式字符串，默认为 'yyyy-MM-dd HH:mm:ss'
  /// 
  /// 支持的格式标记：
  /// - yyyy: 四位年份
  /// - MM: 两位月份
  /// - dd: 两位日期
  /// - HH: 两位小时（24小时制）
  /// - mm: 两位分钟
  /// - ss: 两位秒数
  ///
  /// 返回格式化后的日期时间字符串
  static String formatDateTime(
    DateTime dateTime,
    {String format = 'yyyy-MM-dd HH:mm:ss'}
  ) {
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

  /// 将持续时间格式化为人类可读的字符串
  ///
  /// [duration] 要格式化的持续时间对象
  /// 
  /// 返回包含天、小时、分钟和秒的字符串表示，
  /// 例如："2 days 3 hours 15 minutes 30 seconds"
  static String formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24; // 获取不足一天的小时数
    final minutes = duration.inMinutes % 60; // 获取不足一小时的分钟数
    final seconds = duration.inSeconds % 60; // 获取不足一分钟的秒数

    final List<String> parts = [];

    // 只添加非零的时间单位
    if (days > 0) parts.add('$days days');
    if (hours > 0) parts.add('$hours hours');
    if (minutes > 0) parts.add('$minutes minutes');
    if (seconds > 0) parts.add('$seconds seconds');

    // 如果所有时间单位都为零，返回"0 seconds"
    return parts.isNotEmpty ? parts.join(' ') : '0 seconds';
  }

  /// 获取相对时间描述
  ///
  /// [dateTime] 要计算相对时间的日期时间对象
  /// 
  /// 返回相对于当前时间的描述，例如：
  /// - "Just now"（刚刚）
  /// - "5 minutes ago"（5分钟前）
  /// - "2 hours ago"（2小时前）
  /// - "3 days ago"（3天前）
  /// - "2 months ago"（2个月前）
  /// - "1 year ago"（1年前）
  static String getRelativeTimeDescription(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 30) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 365) {
        return '${(difference.inDays / 30).round()} months ago';
      } else {
        return '${(difference.inDays / 365).round()} years ago';
      }
  }

  /// 计算两个日期之间的天数
  ///
  /// [startDate] 起始日期
  /// [endDate] 结束日期
  /// 
  /// 返回两个日期之间的天数差，如果结束日期早于起始日期，
  /// 则返回负数
  static int getDaysBetween(DateTime startDate, DateTime endDate) {
    return endDate.difference(startDate).inDays;
  }

  /// 获取一周的开始日期（周一）
  ///
  /// [date] 可选参数，指定要计算的日期，默认为当前日期
  /// 
  /// 返回指定日期所在周的周一日期对象
  static DateTime getWeekStartDate({DateTime? date}) {
    final currentDate = date ?? DateTime.now();
    final dayOfWeek = currentDate.weekday - 1; // 0 is Monday，计算当前日期是周几
    return currentDate.subtract(Duration(days: dayOfWeek)); // 减去天数，得到周一的日期
  }

  /// 获取一个月的开始日期（1号）
  ///
  /// [date] 可选参数，指定要计算的日期，默认为当前日期
  /// 
  /// 返回指定日期所在月的1号日期对象
  static DateTime getMonthStartDate({DateTime? date}) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, currentDate.month, 1);
  }

  /// 获取一年的开始日期（1月1日）
  ///
  /// [date] 可选参数，指定要计算的日期，默认为当前日期
  /// 
  /// 返回指定日期所在年的1月1日日期对象
  static DateTime getYearStartDate({DateTime? date}) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, 1, 1);
  }

  /// 检查日期是否为今天
  ///
  /// [dateTime] 要检查的日期时间对象
  /// 
  /// 返回true表示是今天，false表示不是今天
  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  /// 检查日期是否在本周内
  ///
  /// [dateTime] 要检查的日期时间对象
  /// 
  /// 返回true表示在本周内，false表示不在本周内
  static bool isThisWeek(DateTime dateTime) {
    final weekStart = getWeekStartDate(); // 获取本周开始日期（周一）
    // 计算本周结束日期（周日23:59:59）
    final weekEnd = weekStart.add(
      const Duration(days: 6, hours: 23, minutes: 59, seconds: 59),
    );
    // 检查日期是否在本周开始和结束之间
    return dateTime.isAfter(weekStart) && dateTime.isBefore(weekEnd);
  }

  /// 检查日期是否在本月内
  ///
  /// [dateTime] 要检查的日期时间对象
  /// 
  /// 返回true表示在本月内，false表示不在本月内
  static bool isThisMonth(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year && dateTime.month == now.month;
  }

  /// 将秒数格式化为人类可读的时间字符串
  ///
  /// [seconds] 要格式化的秒数
  /// 
  /// 返回格式化为"HH:mm:ss"或"mm:ss"格式的时间字符串
  /// 
  /// 参数：
  /// - seconds: 要格式化的秒数
  /// 
  /// 返回值：格式化后的时间字符串
  static String formatSeconds(int seconds) {
    final hours = (seconds / 3600).floor(); // 计算小时数
    final minutes = ((seconds % 3600) / 60).floor(); // 计算分钟数
    final remainingSeconds = seconds % 60; // 计算剩余秒数

    // 如果小时数大于0，显示完整的时间格式"HH:mm:ss"
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
             '${minutes.toString().padLeft(2, '0')}:'
             '${remainingSeconds.toString().padLeft(2, '0')}';
    } else {
      // 如果小时数为0，只显示分钟和秒"mm:ss"
      return '${minutes.toString().padLeft(2, '0')}:'
             '${remainingSeconds.toString().padLeft(2, '0')}';
    }
  }

  /// 获取下次执行时间
  ///
  /// [lastExecution] 上次执行时间
  /// [intervalDays] 执行间隔天数
  /// 
  /// 返回下次执行时间
  static DateTime getNextExecutionTime(DateTime lastExecution, int intervalDays) {
    return lastExecution.add(Duration(days: intervalDays));
  }

  /// 将日期格式化为'yyyy-MM-dd'字符串
  ///
  /// [dateTime] 要格式化的日期时间对象
  /// 
  /// 返回格式化后的日期字符串
  static String formatDate(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'yyyy-MM-dd');
  }

  /// 将时间格式化为'HH:mm:ss'字符串
  ///
  /// [dateTime] 要格式化的日期时间对象
  /// 
  /// 返回格式化后的时间字符串
  static String formatTime(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'HH:mm:ss');
  }

  /// 将时间格式化为'HH:mm'字符串
  ///
  /// [dateTime] 要格式化的日期时间对象
  /// 
  /// 返回格式化后的时间字符串
  static String formatHourMinute(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'HH:mm');
  }

  /// 根据频率计算下次运行时间
  ///
  /// [lastRunTime] 上次运行时间
  /// [frequency] 频率类型（once、daily、weekly、monthly、custom）
  /// [customIntervalMinutes] 自定义间隔分钟数，默认为60分钟
  /// 
  /// 返回下次运行时间
  static DateTime calculateNextRunTime(
    DateTime lastRunTime,
    String frequency,
    {int customIntervalMinutes = 60}
  ) {
    DateTime nextRun = lastRunTime;
    
    switch (frequency) {
      case 'once':
        // Execute once, no rescheduling needed
        return nextRun;
      case 'daily':
        nextRun = nextRun.add(const Duration(days: 1));
        break;
      case 'weekly':
        nextRun = nextRun.add(const Duration(days: 7));
        break;
      case 'monthly':
        // Calculate next month, handling year rollover and varying month lengths
        int newMonth = nextRun.month + 1;
        int newYear = nextRun.year;
        if (newMonth > 12) {
          newMonth = 1;
          newYear++;
        }
        
        int daysInNewMonth = DateTime(newYear, newMonth + 1, 0).day;
        int day = nextRun.day > daysInNewMonth ? daysInNewMonth : nextRun.day;

        nextRun = DateTime(
          newYear,
          newMonth,
          day,
          nextRun.hour,
          nextRun.minute,
        );
        break;
      case 'custom':
        nextRun = nextRun.add(Duration(minutes: customIntervalMinutes));
        break;
      default:
        throw ArgumentError('Invalid frequency parameter: $frequency');
    }
    
    return nextRun;
  }

  /// 检查任务是否应该在当前时间执行
  ///
  /// [scheduledTime] 计划执行时间
  /// [graceMinutes] 宽限期分钟数，默认为5分钟
  /// 
  /// 返回true表示应该执行，false表示不应该执行
  static bool shouldExecuteNow(DateTime scheduledTime, {int graceMinutes = 5}) {
    final now = DateTime.now();
    
    // Check if current time is after scheduled time and within grace period
    return now.isAfter(scheduledTime) &&
        now.difference(scheduledTime).inMinutes <= graceMinutes;
  }

  /// 获取任务的相对时间描述
  ///
  /// [dateTime] 要计算相对时间的日期时间对象
  /// 
  /// 返回相对于当前时间的描述，例如：
  /// - "刚刚"（Just now）
  /// - "5分钟前"（5 minutes ago）
  /// - "2小时前"（2 hours ago）
  /// - "3天前"（3 days ago）
  /// - 日期格式（超过7天）
  static String getTaskRelativeTimeDescription(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.isNegative) {
      // Future time
      final absDifference = difference.abs();
      
      if (absDifference.inMinutes < 1) {
        return '刚刚';
      } else if (absDifference.inMinutes < 60) {
        return '${absDifference.inMinutes}分钟后';
      } else if (absDifference.inHours < 24) {
        return '${absDifference.inHours}小时后';
      } else if (absDifference.inDays < 7) {
        return '${absDifference.inDays}天后';
      } else {
        return formatDate(dateTime);
      }
    } else {
      // Past time
      if (difference.inMinutes < 1) {
        return '刚刚';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}分钟前';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}小时前';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}天前';
      } else {
        return formatDate(dateTime);
      }
    }
  }

  /// 将分钟数转换为时间间隔描述
  ///
  /// [minutes] 要转换的分钟数
  /// 
  /// 返回时间间隔描述，例如：
  /// - "1分钟"（1 minute）
  /// - "5分钟"（5 minutes）
  /// - "1小时"（1 hour）
  /// - "2小时30分钟"（2 hours 30 minutes）
  /// - "1天"（1 day）
  /// - "2天3小时"（2 days 3 hours）
  static String minutesToIntervalDescription(int minutes) {
    if (minutes < 60) {
      return minutes == 1 ? '1分钟' : '$minutes分钟';
    } else if (minutes < 1440) { // 24 hours
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes > 0) {
        return '$hours小时$remainingMinutes分钟';
      }
      return hours == 1 ? '1小时' : '$hours小时';
    } else {
      final days = minutes ~/ 1440;
      final remainingHours = (minutes % 1440) ~/ 60;
      if (remainingHours > 0) {
        return '$days天$remainingHours小时';
      }
      return days == 1 ? '1天' : '$days天';
    }
  }

  /// 获取星期名称
  ///
  /// [dateTime] 要获取星期名称的日期时间对象
  /// [short] 是否返回缩写形式，默认为false
  /// 
  /// 返回星期名称，例如：
  /// - 完整形式："星期一"、"星期二"等
  /// - 缩写形式："周一"、"周二"等
  static String getWeekdayName(DateTime dateTime, {bool short = false}) {
    const Map<int, String> weekdays = {
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };
    
    const Map<int, String> shortWeekdays = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };
    
    return short ? shortWeekdays[dateTime.weekday]! : weekdays[dateTime.weekday]!;
  }

  /// 获取月份名称
  ///
  /// [month] 月份（1-12）
  /// [short] 是否返回缩写形式，默认为false
  /// 
  /// 返回月份名称，例如：
  /// - 完整形式："一月"、"二月"等
  /// - 缩写形式："1月"、"2月"等
  static String getMonthName(int month, {bool short = false}) {
    const Map<int, String> months = {
      1: 'January',
      2: 'February',
      3: 'March',
      4: 'April',
      5: 'May',
      6: 'June',
      7: 'July',
      8: 'August',
      9: 'September',
      10: 'October',
      11: 'November',
      12: 'December',
    };
    
    const Map<int, String> shortMonths = {
      1: 'Jan',
      2: 'Feb',
      3: 'Mar',
      4: 'Apr',
      5: 'May',
      6: 'Jun',
      7: 'Jul',
      8: 'Aug',
      9: 'Sep',
      10: 'Oct',
      11: 'Nov',
      12: 'Dec',
    };
    
    return short ? shortMonths[month]! : months[month]!;
  }

  /// 使用指定格式解析日期时间字符串
  ///
  /// [dateTimeStr] 要解析的日期时间字符串
  /// [format] 格式字符串，默认为 'yyyy-MM-dd HH:mm:ss'
  /// 
  /// 返回解析后的日期时间对象，解析失败返回null
  static DateTime? parseDateTime(String dateTimeStr, {String format = 'yyyy-MM-dd HH:mm:ss'}) {
    try {
      final DateFormat formatter = DateFormat(format);
      return formatter.parse(dateTimeStr);
    } catch (e) {
      // Fallback to manual parsing if intl parsing fails
      try {
        // Try to parse with yyyy-MM-dd HH:mm:ss format
        if (format == 'yyyy-MM-dd HH:mm:ss') {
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
        // Return null if parsing fails
      }
      return null;
    }
  }

  /// 获取今天的开始时间（00:00:00）
  /// 
  /// 返回今天00:00:00的日期时间对象
  static DateTime getStartOfDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 0, 0, 0);
  }

  /// 获取今天的结束时间（23:59:59）
  /// 
  /// 返回今天23:59:59的日期时间对象
  static DateTime getEndOfDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  /// 检查两个日期是否是同一天
  ///
  /// [date1] 第一个日期
  /// [date2] 第二个日期
  /// 
  /// 返回true表示是同一天，false表示不是同一天
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// 计算两个日期之间的执行时间（毫秒）
  ///
  /// [startTime] 开始时间
  /// [endTime] 结束时间
  /// 
  /// 返回执行时间（毫秒）
  static int calculateExecutionTime(DateTime startTime, DateTime endTime) {
    return endTime.difference(startTime).inMilliseconds;
  }

  /// 生成人类可读的执行时间文本
  ///
  /// [milliseconds] 执行时间（毫秒）
  /// 
  /// 返回格式化的执行时间文本：
  /// - 小于1秒：显示毫秒，如"500 ms"
  /// - 小于1分钟：显示秒，如"1.50 s"
  /// - 大于1分钟：显示分钟，如"2.50 m"
  static String generateExecutionTimeText(int milliseconds) {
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
}