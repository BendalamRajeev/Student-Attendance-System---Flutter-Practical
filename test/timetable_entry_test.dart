import 'package:flutter_test/flutter_test.dart';
import 'package:student_attendance_system/models/timetable_entry.dart';

void main() {
  group('TimetableEntry', () {
    test('should parse time correctly from AM format', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      expect(entry.day, 'Monday');
      expect(entry.startTime, '9:00AM');
      expect(entry.endTime, '12:10PM');
      expect(entry.subjectName, 'Flutter');
      expect(entry.classType, 'PR');
    });

    test('should parse time correctly from PM format', () {
      final entry = TimetableEntry(
        day: 'Tuesday',
        startTime: '1:20PM',
        endTime: '3:20PM',
        subjectName: 'UI/UX',
        classType: 'TUT',
      );

      expect(entry.startTime, '1:20PM');
      expect(entry.endTime, '3:20PM');
    });

    test('should detect active class correctly', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      // Test with a Monday at 10:30 AM
      final testDate = DateTime(2025, 10, 27, 10, 30); // Monday
      final isActive = entry.isActiveNow(testDate);

      // Should be active since 10:30 is between 9:00 and 12:00
      expect(isActive, true);
    });

    test('should not detect active class on wrong day', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      // Test with a Tuesday at 10:30 AM
      final testDate = DateTime(2025, 10, 28, 10, 30); // Tuesday
      final isActive = entry.isActiveNow(testDate);

      // Should not be active since it's Tuesday, not Monday
      expect(isActive, false);
    });

    test('should not detect active class before start time', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      // Test with a Monday at 8:30 AM
      final testDate = DateTime(2025, 10, 27, 8, 30); // Monday
      final isActive = entry.isActiveNow(testDate);

      // Should not be active since 8:30 is before 9:00
      expect(isActive, false);
    });

    test('should not detect active class after end time', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      // Test with a Monday at 12:30 PM
      final testDate = DateTime(2025, 10, 27, 12, 30); // Monday
      final isActive = entry.isActiveNow(testDate);

      // Should not be active since 12:30 is after 12:00
      expect(isActive, false);
    });

    test('should handle afternoon classes correctly', () {
      final entry = TimetableEntry(
        day: 'Friday',
        startTime: '1:20PM',
        endTime: '4:20PM',
        subjectName: 'T&P',
      );

      // Test with a Friday at 2:30 PM
      final testDate = DateTime(2025, 10, 31, 14, 30); // Friday 2:30 PM
      final isActive = entry.isActiveNow(testDate);

      // Should be active since 2:30 PM is between 1:20 PM and 4:20 PM
      expect(isActive, true);
    });

    test('should convert to map correctly', () {
      final entry = TimetableEntry(
        id: 1,
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      final map = entry.toMap();

      expect(map['id'], 1);
      expect(map['day'], 'Monday');
      expect(map['start_time'], '9:00AM');
      expect(map['end_time'], '12:10PM');
      expect(map['subject_name'], 'Flutter');
      expect(map['class_type'], 'PR');
    });

    test('should create from map correctly', () {
      final map = {
        'id': 1,
        'day': 'Monday',
        'start_time': '9:00AM',
        'end_time': '12:10PM',
        'subject_name': 'Flutter',
        'class_type': 'PR',
      };

      final entry = TimetableEntry.fromMap(map);

      expect(entry.id, 1);
      expect(entry.day, 'Monday');
      expect(entry.startTime, '9:00AM');
      expect(entry.endTime, '12:10PM');
      expect(entry.subjectName, 'Flutter');
      expect(entry.classType, 'PR');
    });

    test('should create from JSON correctly', () {
      final json = {
        'day': 'Monday',
        'startTime': '9:00AM',
        'endTime': '12:10PM',
        'subjectName': 'Flutter',
        'classType': 'PR',
      };

      final entry = TimetableEntry.fromJson(json);

      expect(entry.day, 'Monday');
      expect(entry.startTime, '9:00AM');
      expect(entry.endTime, '12:10PM');
      expect(entry.subjectName, 'Flutter');
      expect(entry.classType, 'PR');
    });

    test('should get display time correctly', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      expect(entry.getDisplayTime(), '9:00AM - 12:10PM');
    });

    test('should get full display name with class type', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      expect(entry.getFullDisplayName(), 'Flutter (PR)');
    });

    test('should get full display name without class type', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '1:20PM',
        endTime: '2:20PM',
        subjectName: 'Mentor',
      );

      expect(entry.getFullDisplayName(), 'Mentor');
    });

    test('should handle edge case at exact start time', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      // Test with a Monday at exactly 9:00 AM
      final testDate = DateTime(2025, 10, 27, 9, 0); // Monday 9:00 AM
      final isActive = entry.isActiveNow(testDate);

      // Should be active at exact start time
      expect(isActive, true);
    });

    test('should handle edge case at exact end time', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      // Test with a Monday at exactly 12:00 PM
      final testDate = DateTime(2025, 10, 27, 12, 0); // Monday 12:00 PM
      final isActive = entry.isActiveNow(testDate);

      // Should not be active at exact end time (exclusive)
      expect(isActive, false);
    });

    test('should get correct start DateTime for a date', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      final date = DateTime(2025, 10, 27); // Monday
      final startDateTime = entry.getStartDateTime(date);

      expect(startDateTime.year, 2025);
      expect(startDateTime.month, 10);
      expect(startDateTime.day, 27);
      expect(startDateTime.hour, 9);
      expect(startDateTime.minute, 0);
    });

    test('should get correct end DateTime for a date', () {
      final entry = TimetableEntry(
        day: 'Monday',
        startTime: '9:00AM',
        endTime: '12:10PM',
        subjectName: 'Flutter',
        classType: 'PR',
      );

      final date = DateTime(2025, 10, 27); // Monday
      final endDateTime = entry.getEndDateTime(date);

      expect(endDateTime.year, 2025);
      expect(endDateTime.month, 10);
      expect(endDateTime.day, 27);
      expect(endDateTime.hour, 12);
      expect(endDateTime.minute, 0);
    });
  });
}
