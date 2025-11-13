import 'package:mobx/mobx.dart';

part 'course_detail_store.g.dart';

class CourseDetailStore = _CourseDetailStore with _$CourseDetailStore;

abstract class _CourseDetailStore with Store {
  @observable
  DateTime? selectedDay;

  @observable
  DateTime focusedDay = DateTime.now();

  @observable
  DateTime selectedMonth = DateTime.now();

  @action
  void setSelectedDay(DateTime? day) {
    selectedDay = day;
  }

  @action
  void setFocusedDay(DateTime day) {
    focusedDay = day;
  }

  @action
  void setSelectedMonth(DateTime month) {
    selectedMonth = month;
  }

  @action
  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    this.selectedDay = selectedDay;
    this.focusedDay = focusedDay;
  }

  @action
  void onPageChanged(DateTime focusedDay) {
    this.focusedDay = focusedDay;
    selectedMonth = focusedDay;
  }

  @action
  void reset() {
    selectedDay = null;
    focusedDay = DateTime.now();
    selectedMonth = DateTime.now();
  }
}
