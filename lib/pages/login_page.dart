import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';

@NowaGenerated()
class LoginPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() {
    return _LoginPageState();
  }
}

@NowaGenerated()
class _LoginPageState extends State<LoginPage> {
  final studentIdController = TextEditingController(text: 'STU001');

  final passwordController = TextEditingController(text: 'password123');

  @override
  void dispose() {
    studentIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);
    
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(responsiveStore.getHeight(3)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: responsiveStore.getHeight(5)),
                Container(
                  width: responsiveStore.getHeight(12.5),
                  height: responsiveStore.getHeight(12.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xff3b82f6).withOpacity(0.1),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.school,
                      size: responsiveStore.getIconSize(60),
                      color: const Color(0xff3b82f6),
                    ),
                  ),
                ),
                SizedBox(height: responsiveStore.getHeight(3)),
                Text(
                  'Student Attendance System',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: responsiveStore.getFontSize(24), fontWeight: FontWeight.bold),
                ),
                SizedBox(height: responsiveStore.getHeight(1)),
                Text(
                  'Track your attendance across all courses',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: responsiveStore.getFontSize(14), color: const Color(0xff6b7280)),
                ),
                SizedBox(height: responsiveStore.getHeight(6)),
                TextField(
                  controller: studentIdController,
                  decoration: InputDecoration(
                    hintText: 'Student ID',
                    prefixIcon: const Icon(Icons.badge),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(10)),
                    ),
                  ),
                ),
                SizedBox(height: responsiveStore.getHeight(2)),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(10)),
                    ),
                  ),
                ),
                SizedBox(height: responsiveStore.getHeight(3)),
                Observer(
                  builder: (_) => Column(
                    children: [
                      ElevatedButton(
                        onPressed: authStore.isLoading
                            ? null
                            : () {
                                authStore.login(
                                  studentIdController.text,
                                  passwordController.text,
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: responsiveStore.getHeight(1.75)),
                          backgroundColor: const Color(0xff3b82f6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(10)),
                          ),
                        ),
                        child: authStore.isLoading
                            ? SizedBox(
                                height: responsiveStore.getHeight(2.5),
                                width: responsiveStore.getHeight(2.5),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: responsiveStore.getFontSize(16),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                      if (authStore.errorMessage != null) ...[
                        SizedBox(height: responsiveStore.getHeight(2)),
                        Container(
                          padding: EdgeInsets.all(responsiveStore.getHeight(1.5)),
                          decoration: BoxDecoration(
                            color: const Color(0xfffee2e2),
                            borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(8)),
                            border: Border.all(
                              color: const Color(0xffdc2626),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            authStore.errorMessage!,
                            style: TextStyle(
                              color: const Color(0xffdc2626),
                              fontSize: responsiveStore.getFontSize(14),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
