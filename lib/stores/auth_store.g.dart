// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AuthStore on _AuthStore, Store {
  late final _$currentStudentAtom =
      Atom(name: '_AuthStore.currentStudent', context: context);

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

  late final _$isAuthenticatedAtom =
      Atom(name: '_AuthStore.isAuthenticated', context: context);

  @override
  bool get isAuthenticated {
    _$isAuthenticatedAtom.reportRead();
    return super.isAuthenticated;
  }

  @override
  set isAuthenticated(bool value) {
    _$isAuthenticatedAtom.reportWrite(value, super.isAuthenticated, () {
      super.isAuthenticated = value;
    });
  }

  late final _$isLoadingAtom =
      Atom(name: '_AuthStore.isLoading', context: context);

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
      Atom(name: '_AuthStore.errorMessage', context: context);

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

  late final _$loginAsyncAction =
      AsyncAction('_AuthStore.login', context: context);

  @override
  Future<void> login(String studentId, String password) {
    return _$loginAsyncAction.run(() => super.login(studentId, password));
  }

  late final _$checkAutoLoginAsyncAction =
      AsyncAction('_AuthStore.checkAutoLogin', context: context);

  @override
  Future<void> checkAutoLogin() {
    return _$checkAutoLoginAsyncAction.run(() => super.checkAutoLogin());
  }

  late final _$logoutAsyncAction =
      AsyncAction('_AuthStore.logout', context: context);

  @override
  Future<void> logout() {
    return _$logoutAsyncAction.run(() => super.logout());
  }

  late final _$updateProfileAsyncAction =
      AsyncAction('_AuthStore.updateProfile', context: context);

  @override
  Future<bool> updateProfile(
      {required String name,
      required String email,
      required String department,
      required int semester,
      String? phone}) {
    return _$updateProfileAsyncAction.run(() => super.updateProfile(
        name: name,
        email: email,
        department: department,
        semester: semester,
        phone: phone));
  }

  late final _$_AuthStoreActionController =
      ActionController(name: '_AuthStore', context: context);

  @override
  void clearError() {
    final _$actionInfo =
        _$_AuthStoreActionController.startAction(name: '_AuthStore.clearError');
    try {
      return super.clearError();
    } finally {
      _$_AuthStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
currentStudent: ${currentStudent},
isAuthenticated: ${isAuthenticated},
isLoading: ${isLoading},
errorMessage: ${errorMessage}
    ''';
  }
}
