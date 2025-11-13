import 'dart:async';
import 'package:student_attendance_system/services/database_service.dart';
import 'package:student_attendance_system/models/timetable_entry.dart';

class AutoAbsentService {
  static final AutoAbsentService instance = AutoAbsentService._init();
  Timer? _timer;
  final DatabaseService _db = DatabaseService.instance;

  AutoAbsentService._init();

  /// Start the auto-absent service
  /// This will check every minute if any class has ended without attendance being marked
  void start() {
    _timer?.cancel();
    
    // Run immediately on start
    _checkAndMarkAbsent();
    
    // Then run every minute
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkAndMarkAbsent();
    });
  }

  /// Stop the auto-absent service
  void stop() {
    _timer?.cancel();
  }

  /// Check for classes that have ended and mark absent if not marked
  Future<void> _checkAndMarkAbsent() async {
    try {
      final now = DateTime.now();
      final today = _getDayName(now.weekday);
      
      // Get all timetable entries for today
      final todayClasses = await _db.getTimetableForDay(today);
      
      // For each class, check if it has ended
      for (final classEntry in todayClasses) {
        final endTime = classEntry.getEndDateTime(now);
        
        // If class has ended (current time is past end time)
        if (now.isAfter(endTime)) {
          // Check if attendance was marked for this class today
          final studentId = 1; // TODO: Get from auth store
          final courseId = 1; // TODO: Map subject to course
          
          final existingRecord = await _db.getAttendanceForClass(
            studentId: studentId,
            timetableEntryId: classEntry.id!,
            date: now,
          );
          
          // If no record exists, mark as absent
          if (existingRecord == null) {
            await _db.markAttendanceForClass(
              studentId: studentId,
              courseId: courseId,
              timetableEntryId: classEntry.id!,
              date: now,
              status: 'Absent',
            );
            
            print('Auto-marked absent for ${classEntry.subjectName} at ${now.toString()}');
          }
        }
      }
      
      // Also check for past days (in case app wasn't running)
      await _checkPastDaysAbsent();
      
    } catch (e) {
      print('Error in auto-absent service: $e');
    }
  }

  /// Check past days and mark absent for missed classes
  Future<void> _checkPastDaysAbsent() async {
    try {
      final now = DateTime.now();
      final studentId = 1; // TODO: Get from auth store
      final courseId = 1; // TODO: Map subject to course
      
      // Check last 7 days
      for (int i = 1; i <= 7; i++) {
        final pastDate = now.subtract(Duration(days: i));
        final dayName = _getDayName(pastDate.weekday);
        
        // Get all classes for that day
        final dayClasses = await _db.getTimetableForDay(dayName);
        
        for (final classEntry in dayClasses) {
          final endTime = classEntry.getEndDateTime(pastDate);
          
          // If that class has ended
          if (now.isAfter(endTime)) {
            final existingRecord = await _db.getAttendanceForClass(
              studentId: studentId,
              timetableEntryId: classEntry.id!,
              date: pastDate,
            );
            
            // If no record exists, mark as absent
            if (existingRecord == null) {
              await _db.markAttendanceForClass(
                studentId: studentId,
                courseId: courseId,
                timetableEntryId: classEntry.id!,
                date: pastDate,
                status: 'Absent',
              );
              
              print('Auto-marked absent for past class: ${classEntry.subjectName} on ${pastDate.toString()}');
            }
          }
        }
      }
    } catch (e) {
      print('Error checking past days: $e');
    }
  }

  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  void dispose() {
    stop();
  }
}
