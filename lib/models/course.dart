import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class Course {
  const Course({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.instructor,
    required this.creditHours,
    this.totalClasses = 0,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int,
      courseCode: json['courseCode'] as String,
      courseName: json['courseName'] as String,
      instructor: json['instructor'] as String,
      creditHours: json['creditHours'] as int,
      totalClasses: json['totalClasses'] as int? ?? 0,
    );
  }

  final int id;

  final String courseCode;

  final String courseName;

  final String instructor;

  final int creditHours;

  final int totalClasses;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseCode': courseCode,
      'courseName': courseName,
      'instructor': instructor,
      'creditHours': creditHours,
      'totalClasses': totalClasses,
    };
  }
}
