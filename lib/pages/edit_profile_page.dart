import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _departmentController;
  late TextEditingController _semesterController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final student = authStore.currentStudent;
    _nameController = TextEditingController(text: student?.name ?? '');
    _emailController = TextEditingController(text: student?.email ?? '');
    _departmentController = TextEditingController(text: student?.department ?? '');
    _semesterController = TextEditingController(text: student?.semester.toString() ?? '1');
    _phoneController = TextEditingController(text: student?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    _semesterController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final success = await authStore.updateProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        department: _departmentController.text.trim(),
        semester: int.tryParse(_semesterController.text) ?? 1,
        phone: _phoneController.text.trim(),
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: responsiveStore.getWidth(3)),
                  const Text('Profile updated successfully!'),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(10)),
              ),
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authStore.errorMessage ?? 'Failed to update profile'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: responsiveStore.getFontSize(16),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xff3b82f6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Observer(
        builder: (_) => SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(responsiveStore.getHeight(2)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Avatar Section
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: responsiveStore.getHeight(15),
                          height: responsiveStore.getHeight(15),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xff3b82f6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: responsiveStore.getHeight(1.25),
                                offset: Offset(0, responsiveStore.getHeight(0.5)),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              _nameController.text.isNotEmpty
                                  ? _nameController.text[0].toUpperCase()
                                  : 'S',
                              style: TextStyle(
                                fontSize: responsiveStore.getFontSize(40),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(responsiveStore.getHeight(1)),
                            decoration: const BoxDecoration(
                              color: Color(0xff3b82f6),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: responsiveStore.getIconSize(20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: responsiveStore.getHeight(4)),

                  // Personal Information Card
                  _buildSectionCard(
                    title: 'Personal Information',
                    icon: Icons.person,
                    children: [
                      _buildTextField(
                        controller: _nameController,
                        label: 'Full Name',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: responsiveStore.getHeight(2)),
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: responsiveStore.getHeight(2)),
                      _buildTextField(
                        controller: _phoneController,
                        label: 'Phone Number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                    ],
                  ),
                  SizedBox(height: responsiveStore.getHeight(2)),

                  // Academic Information Card
                  _buildSectionCard(
                    title: 'Academic Information',
                    icon: Icons.school,
                    children: [
                      _buildTextField(
                        controller: _departmentController,
                        label: 'Department',
                        icon: Icons.business_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your department';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: responsiveStore.getHeight(2)),
                      _buildTextField(
                        controller: _semesterController,
                        label: 'Semester',
                        icon: Icons.calendar_today_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your semester';
                          }
                          final semester = int.tryParse(value);
                          if (semester == null || semester < 1 || semester > 8) {
                            return 'Please enter a valid semester (1-8)';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: responsiveStore.getHeight(2)),
                      _buildReadOnlyField(
                        label: 'Student ID',
                        value: authStore.currentStudent?.studentId ?? 'N/A',
                        icon: Icons.badge_outlined,
                      ),
                    ],
                  ),
                  SizedBox(height: responsiveStore.getHeight(4)),

                  // Save Button
                  SizedBox(
                    height: responsiveStore.getHeight(7),
                    child: ElevatedButton(
                      onPressed: authStore.isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff3b82f6),
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: const Color(0xff3b82f6).withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
                        ),
                      ),
                      child: authStore.isLoading
                          ? SizedBox(
                              height: responsiveStore.getHeight(2.5),
                              width: responsiveStore.getHeight(2.5),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.save, size: responsiveStore.getIconSize(24)),
                                SizedBox(width: responsiveStore.getWidth(2)),
                                Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    fontSize: responsiveStore.getFontSize(16),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: responsiveStore.getHeight(2)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(responsiveStore.getHeight(2.5)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: responsiveStore.getHeight(1),
            offset: Offset(0, responsiveStore.getHeight(0.25)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(responsiveStore.getHeight(1)),
                decoration: BoxDecoration(
                  color: const Color(0xff3b82f6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(10)),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xff3b82f6),
                  size: responsiveStore.getIconSize(24),
                ),
              ),
              SizedBox(width: responsiveStore.getWidth(3)),
              Text(
                title,
                style: TextStyle(
                  fontSize: responsiveStore.getFontSize(18),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff1f2937),
                ),
              ),
            ],
          ),
          SizedBox(height: responsiveStore.getHeight(2)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: responsiveStore.getFontSize(16)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: responsiveStore.getFontSize(14)),
        prefixIcon: Icon(icon, size: responsiveStore.getIconSize(20)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
          borderSide: const BorderSide(color: Color(0xffe5e7eb)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
          borderSide: const BorderSide(color: Color(0xffe5e7eb)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
          borderSide: const BorderSide(color: Color(0xff3b82f6), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
          borderSide: const BorderSide(color: Colors.red),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(
          horizontal: responsiveStore.getWidth(4),
          vertical: responsiveStore.getHeight(2),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(responsiveStore.getHeight(2)),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
        border: Border.all(color: const Color(0xffe5e7eb)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: responsiveStore.getIconSize(20)),
          SizedBox(width: responsiveStore.getWidth(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(12),
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: responsiveStore.getHeight(0.5)),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(16),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xff1f2937),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
