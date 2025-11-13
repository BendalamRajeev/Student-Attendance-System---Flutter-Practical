import 'package:flutter/material.dart';

class TimetableEntry {
  final int? id;
  final String day;
  final String startTime;
  final String endTime;
  final String subjectName;
  final String? classType;

  TimetableEntry({
    this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.subjectName,
    this.classType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'day': day,
      'start_time': startTime,
      'end_time': endTime,
      'subject_name': subjectName,
      'class_type': classType,
    };
  }

  factory TimetableEntry.fromMap(Map<String, dynamic> map) {
    return TimetableEntry(
      id: map['id'] as int?,
      day: map['day'] as String,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      subjectName: map['subject_name'] as String,
      classType: map['class_type'] as String?,
    );
  }

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      day: json['day'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      subjectName: json['subjectName'] as String,
      classType: json['classType'] as String?,
    );
  }

  // Helper method to check if current time falls within this class
  bool isActiveNow(DateTime now) {
    final currentDay = _getDayName(now.weekday);
    if (currentDay != day) return false;

    final start = _parseTime(startTime);
    final end = _parseTime(endTime);
    final current = TimeOfDay(hour: now.hour, minute: now.minute);

    return _isTimeInRange(current, start, end);
  }

  // Helper method to get DateTime for a specific date
  DateTime getStartDateTime(DateTime date) {
    final time = _parseTime(startTime);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  DateTime getEndDateTime(DateTime date) {
    final time = _parseTime(endTime);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  TimeOfDay _parseTime(String timeStr) {
    // Parse time like "9:00AM" or "1:20PM"
    final isPM = timeStr.toUpperCase().contains('PM');
    final cleanTime = timeStr.replaceAll(RegExp(r'[APM]'), '').trim();
    final parts = cleanTime.split(':');
    var hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    if (isPM && hour != 12) {
      hour += 12;
    } else if (!isPM && hour == 12) {
      hour = 0;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  bool _isTimeInRange(TimeOfDay current, TimeOfDay start, TimeOfDay end) {
    final currentMinutes = current.hour * 60 + current.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    return currentMinutes >= startMinutes && currentMinutes < endMinutes;
  }

  String getDisplayTime() {
    return '$startTime - $endTime';
  }

  String getFullDisplayName() {
    if (classType != null && classType!.isNotEmpty) {
      return '$subjectName ($classType)';
    }
    return subjectName;
  }

  @override
  String toString() {
    return 'TimetableEntry{day: $day, time: $startTime-$endTime, subject: $subjectName, type: $classType}';
  }
}
