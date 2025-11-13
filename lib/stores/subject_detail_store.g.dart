// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subject_detail_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$SubjectDetailStore on _SubjectDetailStore, Store {
  late final _$isLoadingAtom =
      Atom(name: '_SubjectDetailStore.isLoading', context: context);

  @override
  bool get isLoading {
    _$isLoadingAtom.reportRead();
    return super.isLoading;
  }

  @override
  set isLoading(bool value) {
    _$isLoadingAtom.reportWrite(value, super.isLoading, () {
      super.isLoading = value;
    });
  }

  late final _$attendanceMapAtom =
      Atom(name: '_SubjectDetailStore.attendanceMap', context: context);

  @override
  Map<String, List<Map<String, dynamic>>> get attendanceMap {
    _$attendanceMapAtom.reportRead();
    return super.attendanceMap;
  }

  @override
  set attendanceMap(Map<String, List<Map<String, dynamic>>> value) {
    _$attendanceMapAtom.reportWrite(value, super.attendanceMap, () {
      super.attendanceMap = value;
    });
  }

  late final _$allAttendanceAtom =
      Atom(name: '_SubjectDetailStore.allAttendance', context: context);

  @override
  List<Map<String, dynamic>> get allAttendance {
    _$allAttendanceAtom.reportRead();
    return super.allAttendance;
  }

  @override
  set allAttendance(List<Map<String, dynamic>> value) {
    _$allAttendanceAtom.reportWrite(value, super.allAttendance, () {
      super.allAttendance = value;
    });
  }

  late final _$selectedDayAtom =
      Atom(name: '_SubjectDetailStore.selectedDay', context: context);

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
      Atom(name: '_SubjectDetailStore.focusedDay', context: context);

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

  late final _$loadAttendanceDataAsyncAction =
      AsyncAction('_SubjectDetailStore.loadAttendanceData', context: context);

  @override
  Future<void> loadAttendanceData(String subjectName) {
    return _$loadAttendanceDataAsyncAction
        .run(() => super.loadAttendanceData(subjectName));
  }

  late final _$_SubjectDetailStoreActionController =
      ActionController(name: '_SubjectDetailStore', context: context);

  @override
  void setSelectedDay(DateTime? day) {
    final _$actionInfo = _$_SubjectDetailStoreActionController.startAction(
        name: '_SubjectDetailStore.setSelectedDay');
    try {
      return super.setSelectedDay(day);
    } finally {
      _$_SubjectDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setFocusedDay(DateTime day) {
    final _$actionInfo = _$_SubjectDetailStoreActionController.startAction(
        name: '_SubjectDetailStore.setFocusedDay');
    try {
      return super.setFocusedDay(day);
    } finally {
      _$_SubjectDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearSelectedDay() {
    final _$actionInfo = _$_SubjectDetailStoreActionController.startAction(
        name: '_SubjectDetailStore.clearSelectedDay');
    try {
      return super.clearSelectedDay();
    } finally {
      _$_SubjectDetailStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
isLoading: ${isLoading},
attendanceMap: ${attendanceMap},
allAttendance: ${allAttendance},
selectedDay: ${selectedDay},
focusedDay: ${focusedDay}
    ''';
  }
}
