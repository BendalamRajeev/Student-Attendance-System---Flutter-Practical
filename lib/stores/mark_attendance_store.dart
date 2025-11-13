import 'package:mobx/mobx.dart';

part 'mark_attendance_store.g.dart';

class MarkAttendanceStore = _MarkAttendanceStore with _$MarkAttendanceStore;

abstract class _MarkAttendanceStore with Store {
  @observable
  DateTime selectedDate = DateTime.now();

  @observable
  ObservableMap<int, String> selectedStatuses = ObservableMap<int, String>();

  @action
  void setDate(DateTime date) {
    selectedDate = date;
  }

  @action
  void setStatus(int courseId, String status) {
    selectedStatuses[courseId] = status;
  }

  @action
  void initializeStatuses(List<int> courseIds) {
    for (final id in courseIds) {
      if (!selectedStatuses.containsKey(id)) {
        selectedStatuses[id] = 'Present';
      }
    }
  }

  @action
  void reset() {
    selectedDate = DateTime.now();
    selectedStatuses.clear();
  }
}
