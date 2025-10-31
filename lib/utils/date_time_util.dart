import 'dart:core';

/// 日期时间工具类
class DateTimeUtil {
  /// 格式化日期时间为字符串
  static String formatDateTime(DateTime dateTime, {String format = 'yyyy-MM-dd HH:mm:ss'}) {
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
  
  /// 格式化时间间隔为可读字符串
  static String formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    final List<String> parts = [];
    
    if (days > 0) parts.add('$days天');
    if (hours > 0) parts.add('$hours小时');
    if (minutes > 0) parts.add('$minutes分钟');
    if (seconds > 0) parts.add('$seconds秒');
    
    return parts.isNotEmpty ? parts.join(' ') : '0秒';
  }
  
  /// 获取相对时间描述
  static String getRelativeTimeDescription(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 30) {
      return '${difference.inDays}天前';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).round()}个月前';
    } else {
      return '${(difference.inDays / 365).round()}年前';
    }
  }
  
  /// 计算两个日期之间的天数
  static int getDaysBetween(DateTime startDate, DateTime endDate) {
    return endDate.difference(startDate).inDays;
  }
  
  /// 获取本周的开始日期（周一）
  static DateTime getWeekStartDate([DateTime? date]) {
    final currentDate = date ?? DateTime.now();
    final dayOfWeek = currentDate.weekday - 1; // 0表示周一
    return currentDate.subtract(Duration(days: dayOfWeek));
  }
  
  /// 获取本月的开始日期
  static DateTime getMonthStartDate([DateTime? date]) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, currentDate.month, 1);
  }
  
  /// 获取今年的开始日期
  static DateTime getYearStartDate([DateTime? date]) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, 1, 1);
  }
  
  /// 判断是否是今天
  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year && 
           dateTime.month == now.month && 
           dateTime.day == now.day;
  }
  
  /// 判断是否是本周
  static bool isThisWeek(DateTime dateTime) {
    final weekStart = getWeekStartDate();
    final weekEnd = weekStart.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
    return dateTime.isAfter(weekStart) && dateTime.isBefore(weekEnd);
  }
  
  /// 判断是否是本月
  static bool isThisMonth(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year && dateTime.month == now.month;
  }
  
  /// 将秒转换为小时:分钟:秒格式
  static String formatSeconds(int seconds) {
    final hours = (seconds / 3600).floor();
    final minutes = ((seconds % 3600) / 60).floor();
    final remainingSeconds = seconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
    }
  }
  
  /// 获取下一个执行时间
  static DateTime getNextExecutionTime(DateTime lastExecution, int intervalDays) {
    return lastExecution.add(Duration(days: intervalDays));
  }
}