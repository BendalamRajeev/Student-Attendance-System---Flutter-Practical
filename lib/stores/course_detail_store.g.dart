// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course_detail_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$CourseDetailStore on _CourseDetailStore, Store {
  late final _$selectedDayAtom =
      Atom(name: '_CourseDetailStore.selectedDay', context: context);

  @override
  DateTime? get selectedDay {
    _$selectedDayAtom.reportRead();
    return super.selectedDay;
  }

  @override
  set selectedDay(DateTime? value) {
    _$selectedDayAtom.reportWrite(value, super.selectedDay, () {
      super.selectedDay = value;
    });
  }

  late final _$focusedDayAtom =
      Atom(name: '_CourseDetailStore.focusedDay', context: context);

  @override
  DateTime get focusedDay {
    _$focusedDayAtom.reportRead();
    return super.focusedDay;
  }

  @override
  set focusedDay(DateTime value) {
    _$focusedDayAtom.reportWrite(value, super.focusedDay, () {
      super.focusedDay = value;
    });
  }

  late final _$selectedMonthAtom =
      Atom(name: '_CourseDetailStore.selectedMonth', context: context);

  @override
  DateTime get selectedMonth {
    _$selectedMonthAtom.reportRead();
    return super.selectedMonth;
  }

  @override
  set selectedMonth(DateTime value) {
    _$selectedMonthAtom.reportWrite(value, super.selectedMonth, () {
      super.selectedMonth = value;
    });
  }

  late final _$_CourseDetailStoreActionController =
      ActionController(name: '_CourseDetailStore', context: context);

  @override
  void setSelectedDay(DateTime? day) {
    final _$actionInfo = _$_CourseDetailStoreActionController.startAction(
        name: '_CourseDetailStore.setSelectedDay');
    try {
      return super.setSelectedDay(day);
    } finally {
      _$_CourseDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setFocusedDay(DateTime day) {
    final _$actionInfo = _$_CourseDetailStoreActionController.startAction(
        name: '_CourseDetailStore.setFocusedDay');
    try {
      return super.setFocusedDay(day);
    } finally {
      _$_CourseDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSelectedMonth(DateTime month) {
    final _$actionInfo = _$_CourseDetailStoreActionController.startAction(
        name: '_CourseDetailStore.setSelectedMonth');
    try {
      return super.setSelectedMonth(month);
    } finally {
      _$_CourseDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    final _$actionInfo = _$_CourseDetailStoreActionController.startAction(
        name: '_CourseDetailStore.onDaySelected');
    try {
      return super.onDaySelected(selectedDay, focusedDay);
    } finally {
      _$_CourseDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void onPageChanged(DateTime focusedDay) {
    final _$actionInfo = _$_CourseDetailStoreActionController.startAction(
        name: '_CourseDetailStore.onPageChanged');
    try {
      return super.onPageChanged(focusedDay);
    } finally {
      _$_CourseDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reset() {
    final _$actionInfo = _$_CourseDetailStoreActionController.startAction(
        name: '_CourseDetailStore.reset');
    try {
      return super.reset();
    } finally {
      _$_CourseDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
selectedDay: ${selectedDay},
focusedDay: ${focusedDay},
selectedMonth: ${selectedMonth}
    ''';
  }
}
