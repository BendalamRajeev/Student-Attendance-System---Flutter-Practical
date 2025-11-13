import 'dart:ui';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';

@NowaGenerated()
class AttendanceColors {
  // Status Colors - for attendance status
  static const Color presentGreen = Color(0xff10b981);
  static const Color excellentGreen = Color(0xff16a34a);
  static const Color goodGreen = Color(0xff22c55e);
  static const Color absentRed = Color(0xffef4444);
  static const Color leaveOrange = Color(0xfff59e0b);
  static const Color lateOrange = Color(0xfff97316);
  
  // Threshold Colors - for percentage-based status
  static const Color goodBlue = Color(0xff3b82f6);
  static const Color warningYellow = Color(0xffeab308);
  static const Color criticalRed = Color(0xffdc2626);
  
  // UI Colors - for general UI elements
  static const Color primaryBlue = Color(0xff3b82f6);
  static const Color darkRed = Color(0xffb91c1c);
  static const Color darkOrange = Color(0xffd97706);
  static const Color darkGray = Color(0xff1f2937);
  static const Color mediumGray = Color(0xff6b7280);
  static const Color lightGray = Color(0xff9ca3af);
  static const Color backgroundGray = Color(0xfff9fafb);
  
  // Aliases for backward compatibility
  static const Color neutralGray = mediumGray;
  static const Color dangerRed = criticalRed;

  static Color getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return presentGreen;
      case 'Absent':
        return absentRed;
      case 'Leave':
        return leaveOrange;
      default:
        return neutralGray;
    }
  }

  static Color getAttendanceColor(double percentage) {
    if (percentage >= 75) {
      return goodBlue;
    }
    if (percentage >= 65) {
      return warningYellow;
    }
    return criticalRed;
  }

  static Color getStatColor(AttendanceStats stats) {
    if (stats.isCritical) {
      return criticalRed;
    }
    if (stats.isWarning) {
      return warningYellow;
    }
    return goodBlue;
  }
}
