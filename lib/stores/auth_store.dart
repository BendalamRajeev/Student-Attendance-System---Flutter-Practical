import 'package:mobx/mobx.dart';
import 'package:student_attendance_system/models/student.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/services/database_service.dart';

part 'auth_store.g.dart';

@NowaGenerated()
class AuthStore = _AuthStore with _$AuthStore;

abstract class _AuthStore with Store {
  _AuthStore();

  @observable
  Student? currentStudent;

  @observable
  bool isAuthenticated = false;

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @action
  Future<void> login(String studentId, String password) async {
    isLoading = true;
    errorMessage = null;
    
    try {
      // Query database for student by studentId
      final student = await DatabaseService.instance.getStudentByStudentId(studentId);
      
      if (student == null) {
        errorMessage = 'Invalid Student ID or Password';
        isAuthenticated = false;
        currentStudent = null;
      } else if (student.password != password) {
        errorMessage = 'Invalid Student ID or Password';
        isAuthenticated = false;
        currentStudent = null;
      } else {
        // Valid credentials
        currentStudent = student;
        isAuthenticated = true;
        errorMessage = null;
        
        // Save to shared preferences
        await sharedPrefs.setString('studentId', currentStudent!.studentId);
        await sharedPrefs.setString('studentName', currentStudent!.name);
        await sharedPrefs.setInt('studentDbId', currentStudent!.id);
      }
    } catch (e) {
      errorMessage = 'An error occurred during login: ${e.toString()}';
      isAuthenticated = false;
      currentStudent = null;
    }
    
    isLoading = false;
  }

  @action
  Future<void> checkAutoLogin() async {
    final studentDbId = sharedPrefs.getInt('studentDbId');
    
    if (studentDbId != null) {
      try {
        // Load student from database
        final student = await DatabaseService.instance.getStudent(studentDbId);
        
        if (student != null) {
          currentStudent = student;
          isAuthenticated = true;
        }
      } catch (e) {
        print('Error during auto-login: $e');
        // Clear invalid session
        await logout();
      }
    }
  }

  @action
  Future<void> logout() async {
    currentStudent = null;
    isAuthenticated = false;
    errorMessage = null;
    await sharedPrefs.remove('studentId');
    await sharedPrefs.remove('studentName');
    await sharedPrefs.remove('studentDbId');
  }

  @action
  void clearError() {
    errorMessage = null;
  }

  @action
  Future<bool> updateProfile({
    required String name,
    required String email,
    required String department,
    required int semester,
    String? phone,
  }) async {
    if (currentStudent == null) return false;
    
    isLoading = true;
    errorMessage = null;
    
    try {
      // Create updated student object
      final updatedStudent = Student(
        id: currentStudent!.id,
        name: name,
        email: email,
        studentId: currentStudent!.studentId,
        password: currentStudent!.password,
        semester: semester,
        department: department,
        phone: phone,
      );
      
      // Update in database
      await DatabaseService.instance.updateStudent(updatedStudent);
      
      // Update current student
      currentStudent = updatedStudent;
      
      // Update shared preferences
      await sharedPrefs.setString('studentName', name);
      
      isLoading = false;
      return true;
    } catch (e) {
      errorMessage = 'Failed to update profile: ${e.toString()}';
      isLoading = false;
      return false;
    }
  }
}
