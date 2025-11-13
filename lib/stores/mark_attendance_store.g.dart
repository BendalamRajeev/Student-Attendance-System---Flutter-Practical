// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mark_attendance_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MarkAttendanceStore on _MarkAttendanceStore, Store {
  late final _$selectedDateAtom =
      Atom(name: '_MarkAttendanceStore.selectedDate', context: context);

  @override
  DateTime get selectedDate {
    _$selectedDateAtom.reportRead();
    return super.selectedDate;
  }

  @override
  set selectedDate(DateTime value) {
    _$selectedDateAtom.reportWrite(value, super.selectedDate, () {
      super.selectedDate = value;
    });
  }

  late final _$selectedStatusesAtom =
      Atom(name: '_MarkAttendanceStore.selectedStatuses', context: context);

  @override
  ObservableMap<int, String> get selectedStatuses {
    _$selectedStatusesAtom.reportRead();
    return super.selectedStatuses;
  }

  @override
  set selectedStatuses(ObservableMap<int, String> value) {
    _$selectedStatusesAtom.reportWrite(value, super.selectedStatuses, () {
      super.selectedStatuses = value;
    });
  }

  late final _$_MarkAttendanceStoreActionController =
      ActionController(name: '_MarkAttendanceStore', context: context);

  @override
  void setDate(DateTime date) {
    final _$actionInfo = _$_MarkAttendanceStoreActionController.startAction(
        name: '_MarkAttendanceStore.setDate');
    try {
      return super.setDate(date);
    } finally {
      _$_MarkAttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setStatus(int courseId, String status) {
    final _$actionInfo = _$_MarkAttendanceStoreActionController.startAction(
        name: '_MarkAttendanceStore.setStatus');
    try {
      return super.setStatus(courseId, status);
    } finally {
      _$_MarkAttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void initializeStatuses(List<int> courseIds) {
    final _$actionInfo = _$_MarkAttendanceStoreActionController.startAction(
        name: '_MarkAttendanceStore.initializeStatuses');
    try {
      return super.initializeStatuses(courseIds);
    } finally {
      _$_MarkAttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reset() {
    final _$actionInfo = _$_MarkAttendanceStoreActionController.startAction(
        name: '_MarkAttendanceStore.reset');
    try {
      return super.reset();
    } finally {
      _$_MarkAttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
selectedDate: ${selectedDate},
selectedStatuses: ${selectedStatuses}
    ''';
  }
}
