import 'package:shared_preferences/shared_preferences.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/stores/auth_store.dart';
import 'package:student_attendance_system/stores/attendance_store.dart';
import 'package:student_attendance_system/stores/timetable_store.dart';
import 'package:student_attendance_system/stores/responsive_store.dart';
import 'package:student_attendance_system/stores/subject_detail_store.dart';
import 'package:student_attendance_system/stores/mark_attendance_store.dart';
import 'package:student_attendance_system/stores/course_detail_store.dart';
import 'package:student_attendance_system/pages/login_page.dart';
import 'package:student_attendance_system/pages/dashboard_page.dart';
import 'package:student_attendance_system/services/database_service.dart';
import 'package:student_attendance_system/services/auto_absent_service.dart';
import 'package:student_attendance_system/models/student.dart';

@NowaGenerated()
late final SharedPreferences sharedPrefs;

// Global store instances
late final AuthStore authStore;
late final AttendanceStore attendanceStore;
late final TimetableStore timetableStore;
late final SubjectDetailStore subjectDetailStore;
late final MarkAttendanceStore markAttendanceStore;
late final CourseDetailStore courseDetailStore;
final responsiveStore = ResponsiveStore();

@NowaGenerated()
main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sharedPrefs = await SharedPreferences.getInstance();
  
  // Initialize database with sample students if empty
  await _initializeSampleStudents();
  
  // Initialize MobX stores
  authStore = AuthStore();
  attendanceStore = AttendanceStore();
  timetableStore = TimetableStore();
  subjectDetailStore = SubjectDetailStore();
  markAttendanceStore = MarkAttendanceStore();
  courseDetailStore = CourseDetailStore();

  // Start auto-absent service
  AutoAbsentService.instance.start();

  runApp(const MyApp());
}

@NowaGenerated({'visibleInNowa': false})
class MyApp extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Attendance System',
      theme: ThemeData(
        primaryColor: const Color(0xff3b82f6),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: _buildHome(),
      routes: {
        'LoginPage': (context) => const LoginPage(),
        'DashboardPage': (context) => const DashboardPage(),
      },
    );
  }

  Widget _buildHome() {
    return FutureBuilder(
      future: authStore.checkAutoLogin(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Observer(
          builder: (_) => authStore.isAuthenticated
              ? const DashboardPage()
              : const LoginPage(),
        );
      },
    );
  }
}

// Initialize sample students in database if empty
Future<void> _initializeSampleStudents() async {
  try {
    final students = await DatabaseService.instance.getAllStudents();
    
    if (students.isEmpty) {
      // Add sample students to database
      final sampleStudents = [
        {
          'id': 1,
          'name': 'Ahmed Ibrahim',
          'email': 'ahmed.ibrahim@university.edu',
          'studentId': 'STU001',
          'password': 'password123',
          'semester': 6,
          'department': 'Computer Science',
        },
        {
          'id': 2,
          'name': 'Fatima Khan',
          'email': 'fatima.khan@university.edu',
          'studentId': 'STU002',
          'password': 'password123',
          'semester': 5,
          'department': 'Computer Science',
        },
        {
          'id': 3,
          'name': 'Hassan Ali',
          'email': 'hassan.ali@university.edu',
          'studentId': 'STU003',
          'password': 'password123',
          'semester': 6,
          'department': 'Information Technology',
        },
      ];
      
      for (final studentData in sampleStudents) {
        await DatabaseService.instance.createStudent(
          Student(
            id: studentData['id'] as int,
            name: studentData['name'] as String,
            email: studentData['email'] as String,
            studentId: studentData['studentId'] as String,
            password: studentData['password'] as String,
            semester: studentData['semester'] as int,
            department: studentData['department'] as String,
          ),
        );
      }
      
      print('Sample students initialized in database');
    }
  } catch (e) {
    print('Error initializing sample students: $e');
  }
}
