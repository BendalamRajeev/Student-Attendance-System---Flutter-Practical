import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class AttendanceStats {
  const AttendanceStats({
    required this.courseId,
    required this.courseName,
    required this.totalClasses,
    required this.presentDays,
    required this.absentDays,
    required this.leaveDays,
  });

  final int courseId;

  final String courseName;

  final int totalClasses;

  final int presentDays;

  final int absentDays;

  final int leaveDays;

  double get attendancePercentage {
    if (totalClasses == 0) {
      return 0;
    }
    return ((presentDays + (leaveDays * 0.5)) / totalClasses * 100);
  }

  bool get isWarning {
    return attendancePercentage < 75 && attendancePercentage >= 65;
  }

  bool get isCritical {
    return attendancePercentage < 65;
  }

  bool get isGood {
    return attendancePercentage >= 75;
  }
}
