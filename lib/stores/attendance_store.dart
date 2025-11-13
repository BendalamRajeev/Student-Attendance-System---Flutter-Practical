import 'package:mobx/mobx.dart';
import 'package:student_attendance_system/models/student.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/models/course.dart';
import 'package:student_attendance_system/models/attendance_record.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';
import 'package:student_attendance_system/services/database_service.dart';

part 'attendance_store.g.dart';

@NowaGenerated()
class AttendanceStore = _AttendanceStore with _$AttendanceStore;

abstract class _AttendanceStore with Store {
  _AttendanceStore();

  @observable
  Student? currentStudent;

  @observable
  ObservableList<Course> courses = ObservableList<Course>();

  @observable
  ObservableMap<int, ObservableList<AttendanceRecord>> attendanceRecords = ObservableMap<int, ObservableList<AttendanceRecord>>();

  @observable
  ObservableMap<int, AttendanceStats> statsCache = ObservableMap<int, AttendanceStats>();

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @observable
  int selectedReportTab = 0;

  @action
  void setReportTab(int index) {
    selectedReportTab = index;
  }

  @action
  Future<void> initializeSampleData() async {
    isLoading = true;
    
    // Load courses from timetable subjects
    courses.clear();
    
    try {
      final subjects = await DatabaseService.instance.getAllSubjects();
      int courseId = 1;
      
      for (final subject in subjects) {
        // Get timetable entries for this subject to count total classes
        final entries = await DatabaseService.instance.getTimetableForSubject(subject);
        
        courses.add(Course(
          id: courseId++,
          courseCode: subject.replaceAll(' ', '').toUpperCase(),
          courseName: subject,
          instructor: 'Faculty',
          creditHours: 3,
          totalClasses: entries.length * 10, // Approximate: entries per week * 10 weeks
        ));
      }
      
      // Load actual attendance records from database
      await _loadAttendanceFromDatabase();
      _calculateStats();
    } catch (e) {
      print('Error initializing data: $e');
    } finally {
      isLoading = false;
    }
  }

  Future<void> _loadAttendanceFromDatabase() async {
    attendanceRecords.clear();
    
    try {
      final studentId = 1; // Current student
      final allRecords = await DatabaseService.instance.getAllAttendanceForStudent(studentId);
      
      // Group by course/subject
      for (final record in allRecords) {
        final subjectName = record['subject_name'] as String;
        final course = courses.firstWhere(
          (c) => c.courseName == subjectName,
          orElse: () => courses.first,
        );
        
        if (!attendanceRecords.containsKey(course.id)) {
          attendanceRecords[course.id] = ObservableList<AttendanceRecord>();
        }
        
        attendanceRecords[course.id]?.add(
          AttendanceRecord(
            id: record['id'] as int,
            studentId: record['student_id'] as int,
            courseId: course.id,
            date: DateTime.parse(record['date'] as String),
            status: record['status'] as String,
          ),
        );
      }
    } catch (e) {
      print('Error loading attendance: $e');
    }
  }

  @action
  void setCurrentStudent(Student student) {
    currentStudent = student;
  }

  @action
  Future<void> refreshData() async {
    await initializeSampleData();
  }
  
  @action
  Future<void> reloadAttendance() async {
    try {
      final studentId = 1; // Current student
      
      // Clear existing records
      attendanceRecords.clear();
      
      // Reload from database
      await _loadAttendanceFromDatabase();
      _calculateStats();
    } catch (e) {
      print('Error reloading attendance: $e');
    }
  }
  
  // Check if attendance is marked for a specific timetable entry and date
  bool isAttendanceMarked(int timetableEntryId, DateTime date) {
    for (final courseRecords in attendanceRecords.values) {
      for (final record in courseRecords) {
        if (record.date.year == date.year &&
            record.date.month == date.month &&
            record.date.day == date.day) {
          return true;
        }
      }
    }
    return false;
  }
  
  // Get attendance status for a specific timetable entry and date
  String? getAttendanceStatus(int timetableEntryId, DateTime date) {
    for (final courseRecords in attendanceRecords.values) {
      for (final record in courseRecords) {
        if (record.date.year == date.year &&
            record.date.month == date.month &&
            record.date.day == date.day) {
          return record.status;
        }
      }
    }
    return null;
  }

  @action
  void markAttendance(int courseId, DateTime date, String status) {
    final records = attendanceRecords[courseId] ?? ObservableList<AttendanceRecord>();
    final existingIndex = records.indexWhere(
      (r) =>
          r.date.year == date.year &&
          r.date.month == date.month &&
          r.date.day == date.day,
    );
    if (existingIndex >= 0) {
      attendanceRecords[courseId]?[existingIndex] = AttendanceRecord(
        id: records[existingIndex].id,
        studentId: records[existingIndex].studentId,
        courseId: courseId,
        date: date,
        status: status,
      );
    } else {
      attendanceRecords[courseId]?.add(
        AttendanceRecord(
          id: (attendanceRecords.values.expand((r) => r).isEmpty
              ? 1
              : attendanceRecords.values
                        .expand((r) => r)
                        .map((r) => r.id)
                        .reduce((a, b) => a > b ? a : b) +
                    1),
          studentId: currentStudent?.id ?? 1,
          courseId: courseId,
          date: date,
          status: status,
        ),
      );
    }
    _calculateStats();
  }

  @action
  void _calculateStats() {
    statsCache.clear();
    for (final dynamic course in courses) {
      final records = attendanceRecords[course.id] ?? [];
      int presentDays = 0;
      int absentDays = 0;
      int leaveDays = 0;
      for (final dynamic record in records) {
        switch (record.status) {
          case 'Present':
            presentDays++;
            break;
          case 'Absent':
            absentDays++;
            break;
          case 'Leave':
            leaveDays++;
            break;
        }
      }
      // Use actual attendance records count as total classes
      final totalClasses = records.length;
      
      statsCache[course.id] = AttendanceStats(
        courseId: course.id,
        courseName: course.courseName,
        totalClasses: totalClasses,
        presentDays: presentDays,
        absentDays: absentDays,
        leaveDays: leaveDays,
      );
    }
  }

  AttendanceStats? getStatsForCourse(int courseId) {
    return statsCache[courseId];
  }

  List<AttendanceRecord> getAttendanceByCourse(int courseId) {
    return attendanceRecords[courseId]?.toList() ?? [];
  }

  List<AttendanceRecord> getAttendanceByMonth(
    int courseId,
    int year,
    int month,
  ) {
    final records = attendanceRecords[courseId] ?? ObservableList<AttendanceRecord>();
    return records
        .where((r) => r.date.year == year && r.date.month == month)
        .toList()
        .cast<AttendanceRecord>();
  }

  List<AttendanceStats> getAllStats() {
    return statsCache.values.toList();
  }

  List<AttendanceStats> getWarningStats() {
    return statsCache.values
        .where((s) => s.isWarning || s.isCritical)
        .toList();
  }

  @computed
  double get overallAttendancePercentage {
    if (statsCache.isEmpty) {
      return 0;
    }
    final average =
        statsCache.values
            .map((s) => s.attendancePercentage)
            .reduce((a, b) => a + b) /
        statsCache.length;
    return average;
  }
  
  // Keep old method for backward compatibility
  double getOverallAttendancePercentage() {
    return overallAttendancePercentage;
  }

  @action
  void clearError() {
    errorMessage = null;
  }
}
