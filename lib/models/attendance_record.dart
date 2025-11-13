import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.date,
    required this.status,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as int,
      studentId: json['studentId'] as int,
      courseId: json['courseId'] as int,
      date: DateTime.parse(json['date'] as String),
      status: json['status'] as String,
    );
  }

  final int id;

  final int studentId;

  final int courseId;

  final DateTime date;

  final String status;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'courseId': courseId,
      'date': date.toIso8601String(),
      'status': status,
    };
  }
}
