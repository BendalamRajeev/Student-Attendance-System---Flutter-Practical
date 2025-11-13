import 'package:mobx/mobx.dart';
import 'package:student_attendance_system/services/database_service.dart';

part 'subject_detail_store.g.dart';

class SubjectDetailStore = _SubjectDetailStore with _$SubjectDetailStore;

abstract class _SubjectDetailStore with Store {
  @observable
  bool isLoading = false;

  @observable
  Map<String, List<Map<String, dynamic>>> attendanceMap = {};

  @observable
  List<Map<String, dynamic>> allAttendance = [];

  @observable
  DateTime? selectedDay;

  @observable
  DateTime focusedDay = DateTime.now();

  @action
  void setSelectedDay(DateTime? day) {
    selectedDay = day;
  }

  @action
  void setFocusedDay(DateTime day) {
    focusedDay = day;
  }

  @action
  void clearSelectedDay() {
    selectedDay = null;
  }

  @action
  Future<void> loadAttendanceData(String subjectName) async {
    isLoading = true;
    
    try {
      final studentId = 1; // Current student
      final records = await DatabaseService.instance.getAttendanceForSubject(
        studentId: studentId,
        subjectName: subjectName,
      );
      
      // Group by date
      final Map<String, List<Map<String, dynamic>>> groupedMap = {};
      for (final record in records) {
        final date = record['date'] as String;
        final normalizedDate = date.split(' ')[0];
        
        if (!groupedMap.containsKey(normalizedDate)) {
          groupedMap[normalizedDate] = [];
        }
        groupedMap[normalizedDate]!.add(record);
      }
      
      attendanceMap = groupedMap;
      allAttendance = records;
    } catch (e) {
      print('Error loading attendance: $e');
    } finally {
      isLoading = false;
    }
  }

  void reset() {
    attendanceMap = {};
    allAttendance = [];
    selectedDay = null;
    focusedDay = DateTime.now();
  }
}
