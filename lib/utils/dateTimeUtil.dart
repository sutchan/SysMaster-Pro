import 'dart:core';
import 'package:intl/intl.dart';

/// Date and time utility class
class DateTimeUtil {
  /// Format date time with specified format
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

  /// Format duration to human-readable string
  static String formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    final List<String> parts = [];

    if (days > 0) parts.add('$days days');
    if (hours > 0) parts.add('$hours hours');
    if (minutes > 0) parts.add('$minutes minutes');
    if (seconds > 0) parts.add('$seconds seconds');

    return parts.isNotEmpty ? parts.join(' ') : '0 seconds';
  }

  /// Get relative time description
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

  /// Calculate days between two dates
  static int getDaysBetween(DateTime startDate, DateTime endDate) {
    return endDate.difference(startDate).inDays;
  }

  /// Get the start date of the week
  static DateTime getWeekStartDate({DateTime? date}) {
    final currentDate = date ?? DateTime.now();
    final dayOfWeek = currentDate.weekday - 1; // 0 is Monday
    return currentDate.subtract(Duration(days: dayOfWeek));
  }

  /// Get the start date of the month
  static DateTime getMonthStartDate({DateTime? date}) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, currentDate.month, 1);
  }

  /// Get the start date of the year
  static DateTime getYearStartDate({DateTime? date}) {
    final currentDate = date ?? DateTime.now();
    return DateTime(currentDate.year, 1, 1);
  }

  /// Check if date is today
  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  /// Check if date is in this week
  static bool isThisWeek(DateTime dateTime) {
    final weekStart = getWeekStartDate();
    final weekEnd = weekStart
        .add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
    return dateTime.isAfter(weekStart) && dateTime.isBefore(weekEnd);
  }

  /// Check if date is in this month
  static bool isThisMonth(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year && dateTime.month == now.month;
  }

  /// Format seconds to human-readable string with appropriate units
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

  /// Get next execution time
  static DateTime getNextExecutionTime(DateTime lastExecution, int intervalDays) {
    return lastExecution.add(Duration(days: intervalDays));
  }

  /// Format date to 'yyyy-MM-dd' string
  static String formatDate(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'yyyy-MM-dd');
  }

  /// Format time to 'HH:mm:ss' string
  static String formatTime(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'HH:mm:ss');
  }

  /// Format time to 'HH:mm' string
  static String formatHourMinute(DateTime dateTime) {
    return formatDateTime(dateTime, format: 'HH:mm');
  }

  /// Calculate next run time based on frequency
  static DateTime calculateNextRunTime(DateTime lastRunTime, String frequency, {int customIntervalMinutes = 60}) {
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
        
        nextRun = DateTime(newYear, newMonth, day, nextRun.hour, nextRun.minute);
        break;
      case 'custom':
        nextRun = nextRun.add(Duration(minutes: customIntervalMinutes));
        break;
      default:
        throw ArgumentError('Invalid frequency parameter: $frequency');
    }
    
    return nextRun;
  }

  /// Check if task should execute now based on scheduled time
  static bool shouldExecuteNow(DateTime scheduledTime, {int graceMinutes = 5}) {
    final now = DateTime.now();
    
    // Check if current time is after scheduled time and within grace period
    return now.isAfter(scheduledTime) && now.difference(scheduledTime).inMinutes <= graceMinutes;
  }

  /// Get relative time description for tasks
  static String getTaskRelativeTimeDescription(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.isNegative) {
      // Future time
      final absDifference = difference.abs();
      
      if (absDifference.inMinutes < 1) {
        return 'Just now';
      } else if (absDifference.inMinutes < 60) {
        return '$absDifference.inMinutes minutes ago';
      } else if (absDifference.inHours < 24) {
        return '$absDifference.inHours hours ago';
      } else if (absDifference.inDays < 7) {
        return '$absDifference.inDays days ago';
      } else {
        return formatDate(dateTime);
      }
    } else {
      // Past time
      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '$difference.inMinutes minutes ago';
      } else if (difference.inHours < 24) {
        return '$difference.inHours hours ago';
      } else if (difference.inDays < 7) {
        return '$difference.inDays days ago';
      } else {
        return formatDate(dateTime);
      }
    }
  }

  /// Convert minutes to human-readable interval description
  static String minutesToIntervalDescription(int minutes) {
    if (minutes < 60) {
      return '$minutes minutes';
    } else if (minutes < 1440) { // 24 hours
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes > 0) {
        return '$hours hours $remainingMinutes minutes';
      }
      return '$hours hours';
    } else {
      final days = minutes ~/ 1440;
      final remainingHours = (minutes % 1440) ~/ 60;
      if (remainingHours > 0) {
        return '$days days $remainingHours hours';
      }
      return '$days days';
    }
  }

  /// Get weekday name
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

  /// Get formatted date time string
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

  /// Parse date time string with specified format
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

  /// Get the start of today (00:00:00)
  static DateTime getStartOfDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 0, 0, 0);
  }

  /// Get the end of today (23:59:59)
  static DateTime getEndOfDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  /// Check if two dates are the same day
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && 
           date1.month == date2.month && 
           date1.day == date2.day;
  }

  /// Calculate execution time in milliseconds between two dates
  static int calculateExecutionTime(DateTime startTime, DateTime endTime) {
    return endTime.difference(startTime).inMilliseconds;
  }

  /// Generate human-readable execution time text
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