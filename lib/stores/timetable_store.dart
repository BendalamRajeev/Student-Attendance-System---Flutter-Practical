import 'package:mobx/mobx.dart';
import 'package:student_attendance_system/models/timetable_entry.dart';
import 'package:student_attendance_system/services/database_service.dart';
import 'dart:async';

part 'timetable_store.g.dart';

class TimetableStore = _TimetableStore with _$TimetableStore;

abstract class _TimetableStore with Store {
  final DatabaseService _db = DatabaseService.instance;
  Timer? _timer;

  @observable
  ObservableList<TimetableEntry> allEntries = ObservableList<TimetableEntry>();

  @observable
  TimetableEntry? currentActiveClass;

  @observable
  TimetableEntry? nextClass;

  @observable
  bool isLoading = false;

  @observable
  String? error;

  @action
  Future<void> loadTimetable() async {
    isLoading = true;
    error = null;
    try {
      final entries = await _db.getAllTimetableEntries();
      allEntries = ObservableList.of(entries);
      updateActiveClass();
      startAutoRefresh();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
    }
  }

  @action
  void updateActiveClass() {
    final now = DateTime.now();
    currentActiveClass = null;
    nextClass = null;

    // Find active class
    for (final entry in allEntries) {
      if (entry.isActiveNow(now)) {
        currentActiveClass = entry;
        break;
      }
    }

    // Find next class if no active class
    if (currentActiveClass == null) {
      final currentDay = _getDayName(now.weekday);
      final todayClasses = allEntries.where((e) => e.day == currentDay).toList();
      
      for (final entry in todayClasses) {
        final startTime = entry.getStartDateTime(now);
        if (startTime.isAfter(now)) {
          nextClass = entry;
          break;
        }
      }

      // If no class today, find next day's first class
      if (nextClass == null) {
        for (int i = 1; i <= 7; i++) {
          final nextDate = now.add(Duration(days: i));
          final nextDay = _getDayName(nextDate.weekday);
          final nextDayClasses = allEntries.where((e) => e.day == nextDay).toList();
          
          if (nextDayClasses.isNotEmpty) {
            nextClass = nextDayClasses.first;
            break;
          }
        }
      }
    }
  }

  @action
  void startAutoRefresh() {
    _timer?.cancel();
    // Refresh every minute to check for active class changes
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      updateActiveClass();
    });
  }

  @action
  void stopAutoRefresh() {
    _timer?.cancel();
  }

  @computed
  List<TimetableEntry> get todayClasses {
    final now = DateTime.now();
    final today = _getDayName(now.weekday);
    return allEntries.where((e) => e.day == today).toList();
  }

  @computed
  List<String> get allSubjects {
    final subjects = allEntries.map((e) => e.subjectName).toSet().toList();
    subjects.sort();
    return subjects;
  }

  List<TimetableEntry> getEntriesForSubject(String subjectName) {
    return allEntries.where((e) => e.subjectName == subjectName).toList();
  }

  List<TimetableEntry> getEntriesForDay(String day) {
    return allEntries.where((e) => e.day == day).toList();
  }

  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  void dispose() {
    stopAutoRefresh();
  }
}
