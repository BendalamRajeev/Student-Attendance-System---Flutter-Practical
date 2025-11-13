import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';
import 'package:student_attendance_system/utils/attendance_calculator.dart';

@NowaGenerated()
class ReportGenerator {
  static String generateMonthlyReport(
    AttendanceStats stats,
    int month,
    int year,
  ) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final monthName = months[month - 1];
    return 'Monthly Attendance Report\n${stats.courseName}\nMonth: $monthName $year\n\nTotal Classes: ${stats.totalClasses}\nPresent Days: ${stats.presentDays}\nAbsent Days: ${stats.absentDays}\nLeave Days: ${stats.leaveDays}\nAttendance Percentage: ${stats.attendancePercentage.toStringAsFixed(2)}%\n\nStatus: ${AttendanceCalculator.getAttendanceStatus(stats.attendancePercentage)}\n';
  }

  static String generateSemesterReport(List<AttendanceStats> allStats) {
    final buffer = StringBuffer();
    buffer.writeln('SEMESTER ATTENDANCE REPORT');
    buffer.writeln(
      'Generated: ${AttendanceCalculator.dateDisplay(DateTime.now())}',
    );
    buffer.writeln('');
    double totalPercentage = 0;
    for (final dynamic stats in allStats) {
      buffer.writeln('Course: ${stats.courseName}');
      buffer.writeln(
        'Attendance: ${stats.attendancePercentage.toStringAsFixed(2)}%',
      );
      buffer.writeln('---');
      totalPercentage += stats.attendancePercentage;
    }
    final average = totalPercentage / allStats.length;
    buffer.writeln('');
    buffer.writeln('Overall Attendance: ${average.toStringAsFixed(2)}%');
    return buffer.toString();
  }
}
