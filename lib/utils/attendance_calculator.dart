import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class AttendanceCalculator {
  static double calculatePercentage(
    int presentDays,
    int totalClasses,
    int leaveDays,
  ) {
    if (totalClasses == 0) {
      return 0;
    }
    return ((presentDays + (leaveDays * 0.5)) / totalClasses * 100);
  }

  static String formatPercentage(double percentage) {
    return '${percentage.toStringAsFixed(1)}%';
  }

  static String getAttendanceStatus(double percentage) {
    if (percentage >= 80) {
      return 'Excellent';
    }
    if (percentage >= 75) {
      return 'Good';
    }
    if (percentage >= 65) {
      return 'Warning';
    }
    return 'Critical';
  }

  static int daysUntilWarning(
    int presentDays,
    int totalClasses,
    int leaveDays,
  ) {
    final currentPercentage = calculatePercentage(
      presentDays,
      totalClasses,
      leaveDays,
    );
    if (currentPercentage >= 75) {
      final daysAllowed =
          ((75 * totalClasses) - (presentDays * 100) + (leaveDays * 50)) / 100;
      return daysAllowed.ceil();
    }
    return 0;
  }

  static String monthYearDisplay(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  static String dateDisplay(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String dayDisplay(DateTime date) {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[date.weekday - 1];
  }

  static String shortDateDisplay(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
