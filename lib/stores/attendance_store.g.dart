// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AttendanceStore on _AttendanceStore, Store {
  Computed<double>? _$overallAttendancePercentageComputed;

  @override
  double get overallAttendancePercentage =>
      (_$overallAttendancePercentageComputed ??= Computed<double>(
              () => super.overallAttendancePercentage,
              name: '_AttendanceStore.overallAttendancePercentage'))
          .value;

  late final _$currentStudentAtom =
      Atom(name: '_AttendanceStore.currentStudent', context: context);

  @override
  Student? get currentStudent {
    _$currentStudentAtom.reportRead();
    return super.currentStudent;
  }

  @override
  set currentStudent(Student? value) {
    _$currentStudentAtom.reportWrite(value, super.currentStudent, () {
      super.currentStudent = value;
    });
  }

  late final _$coursesAtom =
      Atom(name: '_AttendanceStore.courses', context: context);

  @override
  ObservableList<Course> get courses {
    _$coursesAtom.reportRead();
    return super.courses;
  }

  @override
  set courses(ObservableList<Course> value) {
    _$coursesAtom.reportWrite(value, super.courses, () {
      super.courses = value;
    });
  }

  late final _$attendanceRecordsAtom =
      Atom(name: '_AttendanceStore.attendanceRecords', context: context);

  @override
  ObservableMap<int, ObservableList<AttendanceRecord>> get attendanceRecords {
    _$attendanceRecordsAtom.reportRead();
    return super.attendanceRecords;
  }

  @override
  set attendanceRecords(
      ObservableMap<int, ObservableList<AttendanceRecord>> value) {
    _$attendanceRecordsAtom.reportWrite(value, super.attendanceRecords, () {
      super.attendanceRecords = value;
    });
  }

  late final _$statsCacheAtom =
      Atom(name: '_AttendanceStore.statsCache', context: context);

  @override
  ObservableMap<int, AttendanceStats> get statsCache {
    _$statsCacheAtom.reportRead();
    return super.statsCache;
  }

  @override
  set statsCache(ObservableMap<int, AttendanceStats> value) {
    _$statsCacheAtom.reportWrite(value, super.statsCache, () {
      super.statsCache = value;
    });
  }

  late final _$isLoadingAtom =
      Atom(name: '_AttendanceStore.isLoading', context: context);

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

  late final _$errorMessageAtom =
      Atom(name: '_AttendanceStore.errorMessage', context: context);

  @override
  String? get errorMessage {
    _$errorMessageAtom.reportRead();
    return super.errorMessage;
  }

  @override
  set errorMessage(String? value) {
    _$errorMessageAtom.reportWrite(value, super.errorMessage, () {
      super.errorMessage = value;
    });
  }

  late final _$selectedReportTabAtom =
      Atom(name: '_AttendanceStore.selectedReportTab', context: context);

  @override
  int get selectedReportTab {
    _$selectedReportTabAtom.reportRead();
    return super.selectedReportTab;
  }

  @override
  set selectedReportTab(int value) {
    _$selectedReportTabAtom.reportWrite(value, super.selectedReportTab, () {
      super.selectedReportTab = value;
    });
  }

  late final _$initializeSampleDataAsyncAction =
      AsyncAction('_AttendanceStore.initializeSampleData', context: context);

  @override
  Future<void> initializeSampleData() {
    return _$initializeSampleDataAsyncAction
        .run(() => super.initializeSampleData());
  }

  late final _$refreshDataAsyncAction =
      AsyncAction('_AttendanceStore.refreshData', context: context);

  @override
  Future<void> refreshData() {
    return _$refreshDataAsyncAction.run(() => super.refreshData());
  }

  late final _$_AttendanceStoreActionController =
      ActionController(name: '_AttendanceStore', context: context);

  @override
  void setReportTab(int index) {
    final _$actionInfo = _$_AttendanceStoreActionController.startAction(
        name: '_AttendanceStore.setReportTab');
    try {
      return super.setReportTab(index);
    } finally {
      _$_AttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setCurrentStudent(Student student) {
    final _$actionInfo = _$_AttendanceStoreActionController.startAction(
        name: '_AttendanceStore.setCurrentStudent');
    try {
      return super.setCurrentStudent(student);
    } finally {
      _$_AttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void markAttendance(int courseId, DateTime date, String status) {
    final _$actionInfo = _$_AttendanceStoreActionController.startAction(
        name: '_AttendanceStore.markAttendance');
    try {
      return super.markAttendance(courseId, date, status);
    } finally {
      _$_AttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _calculateStats() {
    final _$actionInfo = _$_AttendanceStoreActionController.startAction(
        name: '_AttendanceStore._calculateStats');
    try {
      return super._calculateStats();
    } finally {
      _$_AttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearError() {
    final _$actionInfo = _$_AttendanceStoreActionController.startAction(
        name: '_AttendanceStore.clearError');
    try {
      return super.clearError();
    } finally {
      _$_AttendanceStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
currentStudent: ${currentStudent},
courses: ${courses},
attendanceRecords: ${attendanceRecords},
statsCache: ${statsCache},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
selectedReportTab: ${selectedReportTab},
overallAttendancePercentage: ${overallAttendancePercentage}
    ''';
  }
}
