import 'package:flutter_test/flutter_test.dart';
import 'package:student_attendance_system/utils/attendance_calculator.dart';

void main() {
  group('AttendanceCalculator Tests', () {
    test('dateDisplay formats date correctly', () {
      final date = DateTime(2025, 10, 23);
      final result = AttendanceCalculator.dateDisplay(date);
      expect(result, contains('Oct'));
      expect(result, contains('23'));
      expect(result, contains('2025'));
    });

    test('monthYearDisplay formats month and year correctly', () {
      final date = DateTime(2025, 10, 1);
      final result = AttendanceCalculator.monthYearDisplay(date);
      expect(result, contains('Oct'));
      expect(result, contains('2025'));
    });

    test('isSameDay returns true for same dates', () {
      final date1 = DateTime(2025, 10, 23, 10, 30);
      final date2 = DateTime(2025, 10, 23, 15, 45);
      expect(AttendanceCalculator.isSameDay(date1, date2), true);
    });

    test('isSameDay returns false for different dates', () {
      final date1 = DateTime(2025, 10, 23);
      final date2 = DateTime(2025, 10, 24);
      expect(AttendanceCalculator.isSameDay(date1, date2), false);
    });

    test('getAttendanceStatus returns Excellent for >= 80%', () {
      expect(AttendanceCalculator.getAttendanceStatus(95), 'Excellent');
      expect(AttendanceCalculator.getAttendanceStatus(80), 'Excellent');
    });

    test('getAttendanceStatus returns Good for 75-79%', () {
      expect(AttendanceCalculator.getAttendanceStatus(77), 'Good');
      expect(AttendanceCalculator.getAttendanceStatus(75), 'Good');
    });

    test('getAttendanceStatus returns Warning for 65-74%', () {
      expect(AttendanceCalculator.getAttendanceStatus(70), 'Warning');
      expect(AttendanceCalculator.getAttendanceStatus(65), 'Warning');
    });

    test('getAttendanceStatus returns Critical for < 65%', () {
      expect(AttendanceCalculator.getAttendanceStatus(60), 'Critical');
      expect(AttendanceCalculator.getAttendanceStatus(50), 'Critical');
    });

    test('calculatePercentage returns correct percentage', () {
      expect(AttendanceCalculator.calculatePercentage(16, 20, 0), 80.0);
      expect(AttendanceCalculator.calculatePercentage(15, 20, 0), 75.0);
      expect(AttendanceCalculator.calculatePercentage(0, 100, 0), 0.0);
    });

    test('calculatePercentage handles zero total', () {
      expect(AttendanceCalculator.calculatePercentage(10, 0, 0), 0.0);
    });

    test('calculatePercentage with leave days (half credit)', () {
      // 18 present + (2 leave * 0.5) = 19 effective / 20 total = 95%
      final percentage = AttendanceCalculator.calculatePercentage(18, 20, 2);
      expect(percentage, 95.0);
    });

    test('calculatePercentage with leave days handles zero total', () {
      final percentage = AttendanceCalculator.calculatePercentage(10, 0, 5);
      expect(percentage, 0.0);
    });
  });
}
