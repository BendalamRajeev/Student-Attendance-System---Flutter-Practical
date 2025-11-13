// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timetable_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$TimetableStore on _TimetableStore, Store {
  Computed<List<TimetableEntry>>? _$todayClassesComputed;

  @override
  List<TimetableEntry> get todayClasses => (_$todayClassesComputed ??=
          Computed<List<TimetableEntry>>(() => super.todayClasses,
              name: '_TimetableStore.todayClasses'))
      .value;
  Computed<List<String>>? _$allSubjectsComputed;

  @override
  List<String> get allSubjects =>
      (_$allSubjectsComputed ??= Computed<List<String>>(() => super.allSubjects,
              name: '_TimetableStore.allSubjects'))
          .value;

  late final _$allEntriesAtom =
      Atom(name: '_TimetableStore.allEntries', context: context);

  @override
  ObservableList<TimetableEntry> get allEntries {
    _$allEntriesAtom.reportRead();
    return super.allEntries;
  }

  @override
  set allEntries(ObservableList<TimetableEntry> value) {
    _$allEntriesAtom.reportWrite(value, super.allEntries, () {
      super.allEntries = value;
    });
  }

  late final _$currentActiveClassAtom =
      Atom(name: '_TimetableStore.currentActiveClass', context: context);

  @override
  TimetableEntry? get currentActiveClass {
    _$currentActiveClassAtom.reportRead();
    return super.currentActiveClass;
  }

  @override
  set currentActiveClass(TimetableEntry? value) {
    _$currentActiveClassAtom.reportWrite(value, super.currentActiveClass, () {
      super.currentActiveClass = value;
    });
  }

  late final _$nextClassAtom =
      Atom(name: '_TimetableStore.nextClass', context: context);

  @override
  TimetableEntry? get nextClass {
    _$nextClassAtom.reportRead();
    return super.nextClass;
  }

  @override
  set nextClass(TimetableEntry? value) {
    _$nextClassAtom.reportWrite(value, super.nextClass, () {
      super.nextClass = value;
    });
  }

  late final _$isLoadingAtom =
      Atom(name: '_TimetableStore.isLoading', context: context);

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

  late final _$errorAtom =
      Atom(name: '_TimetableStore.error', context: context);

  @override
  String? get error {
    _$errorAtom.reportRead();
    return super.error;
  }

  @override
  set error(String? value) {
    _$errorAtom.reportWrite(value, super.error, () {
      super.error = value;
    });
  }

  late final _$loadTimetableAsyncAction =
      AsyncAction('_TimetableStore.loadTimetable', context: context);

  @override
  Future<void> loadTimetable() {
    return _$loadTimetableAsyncAction.run(() => super.loadTimetable());
  }

  late final _$_TimetableStoreActionController =
      ActionController(name: '_TimetableStore', context: context);

  @override
  void updateActiveClass() {
    final _$actionInfo = _$_TimetableStoreActionController.startAction(
        name: '_TimetableStore.updateActiveClass');
    try {
      return super.updateActiveClass();
    } finally {
      _$_TimetableStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void startAutoRefresh() {
    final _$actionInfo = _$_TimetableStoreActionController.startAction(
        name: '_TimetableStore.startAutoRefresh');
    try {
      return super.startAutoRefresh();
    } finally {
      _$_TimetableStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void stopAutoRefresh() {
    final _$actionInfo = _$_TimetableStoreActionController.startAction(
        name: '_TimetableStore.stopAutoRefresh');
    try {
      return super.stopAutoRefresh();
    } finally {
      _$_TimetableStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
allEntries: ${allEntries},
currentActiveClass: ${currentActiveClass},
nextClass: ${nextClass},
isLoading: ${isLoading},
error: ${error},
todayClasses: ${todayClasses},
allSubjects: ${allSubjects}
    ''';
  }
}
