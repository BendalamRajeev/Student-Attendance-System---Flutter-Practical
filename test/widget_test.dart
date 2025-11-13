import 'package:flutter_test/flutter_test.dart';
import 'package:student_attendance_system/models/timetable_entry.dart';

void main() {
  group('TimetableEntry Basic Tests', () {
    test('should create timetable entry correctly', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:00PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      expect(entry.day, 'Monday');
      expect(entry.subjectName, 'Flutter');
      expect(entry.classType, 'PR');
    });

    test('should get display time correctly', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:00PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      expect(entry.getDisplayTime(), '9:00AM - 12:00PM');
    });

    test('should get full display name with class type', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:00PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      expect(entry.getFullDisplayName(), 'Flutter (PR)');
    });
  });
}
