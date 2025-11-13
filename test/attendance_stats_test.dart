import 'package:flutter_test/flutter_test.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';

void main() {
  group('AttendanceStats Tests', () {
    test('attendancePercentage calculates correctly for present only', () {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 16,
        absentDays: 4,
        leaveDays: 0,
      );
      
      expect(stats.attendancePercentage, 80.0);
    });

    test('attendancePercentage calculates correctly with leave days', () {
      // 15 present + (5 leave * 0.5) = 17.5 / 20 = 87.5%
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 15,
        absentDays: 0,
        leaveDays: 5,
      );
      
      expect(stats.attendancePercentage, 87.5);
    });

    test('attendancePercentage returns 0 for zero total classes', () {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 0,
        presentDays: 0,
        absentDays: 0,
        leaveDays: 0,
      );
      
      expect(stats.attendancePercentage, 0.0);
    });

    test('isGood returns true for >= 75%', () {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 15,
        absentDays: 5,
        leaveDays: 0,
      );
      
      expect(stats.isGood, true);
      expect(stats.isWarning, false);
      expect(stats.isCritical, false);
    });

    test('isWarning returns true for 65-74%', () {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 14,
        absentDays: 6,
        leaveDays: 0,
      );
      
      expect(stats.attendancePercentage, 70.0);
      expect(stats.isGood, false);
      expect(stats.isWarning, true);
      expect(stats.isCritical, false);
    });

    test('isCritical returns true for < 65%', () {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 12,
        absentDays: 8,
        leaveDays: 0,
      );
      
      expect(stats.attendancePercentage, 60.0);
      expect(stats.isGood, false);
      expect(stats.isWarning, false);
      expect(stats.isCritical, true);
    });

    test('boundary test: exactly 75% is good', () {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 15,
        absentDays: 5,
        leaveDays: 0,
      );
      
      expect(stats.attendancePercentage, 75.0);
      expect(stats.isGood, true);
    });

    test('boundary test: exactly 65% is warning', () {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 13,
        absentDays: 7,
        leaveDays: 0,
      );
      
      expect(stats.attendancePercentage, 65.0);
      expect(stats.isWarning, true);
      expect(stats.isCritical, false);
    });

    test('complex scenario with all attendance types', () {
      // 10 present + (4 leave * 0.5) = 12 / 20 = 60%
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 10,
        absentDays: 6,
        leaveDays: 4,
      );
      
      expect(stats.attendancePercentage, 60.0);
      expect(stats.isCritical, true);
    });
  });
}
