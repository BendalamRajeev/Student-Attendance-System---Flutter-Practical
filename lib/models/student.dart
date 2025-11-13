import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class Student {
  const Student({
    required this.id,
    required this.name,
    required this.email,
    required this.studentId,
    required this.password,
    this.semester = 1,
    this.department = 'Computer Science',
    this.phone,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      studentId: json['studentId'] as String,
      password: json['password'] as String,
      semester: json['semester'] as int? ?? 1,
      department: json['department'] as String? ?? 'Computer Science',
      phone: json['phone'] as String?,
    );
  }

  final int id;

  final String name;

  final String email;

  final String studentId;

  final String password;

  final int semester;

  final String department;

  final String? phone;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'studentId': studentId,
      'password': password,
      'semester': semester,
      'department': department,
      'phone': phone,
    };
  }
}
