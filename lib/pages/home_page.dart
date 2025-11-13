import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/pages/edit_profile_page.dart';

@NowaGenerated()
class HomePage extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);
    
    return Observer(
      builder: (_) {
        final student = authStore.currentStudent;
        final allStats = attendanceStore.getAllStats();
        final overallPercentage = attendanceStore.getOverallAttendancePercentage();
        
        // Calculate total classes and present
        int totalClasses = 0;
        int totalPresent = 0;
        for (final stat in allStats) {
          totalClasses += stat.totalClasses;
          totalPresent += stat.presentDays;
        }

        return Scaffold(
          backgroundColor: Colors.grey[50],
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Profile Header
                Container(
                  width: double.infinity,
                  color: const Color(0xff3b82f6),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        responsiveStore.getHeight(3),
                        responsiveStore.getHeight(3),
                        responsiveStore.getHeight(3),
                        responsiveStore.getHeight(5),
                      ),
                      child: Column(
                        children: [
                          // Profile Avatar
                          Container(
                            width: responsiveStore.getHeight(12.5),
                            height: responsiveStore.getHeight(12.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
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
                                student?.name.substring(0, 1).toUpperCase() ?? 'S',
                                style: TextStyle(
                                  fontSize: responsiveStore.getFontSize(32),
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xff3b82f6),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: responsiveStore.getHeight(2)),
                          // Student Name
                          Text(
                            student?.name ?? 'Student',
                            style: TextStyle(
                              fontSize: responsiveStore.getFontSize(20),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: responsiveStore.getHeight(0.5)),
                          // Student ID
                          Text(
                            student?.studentId ?? 'STU001',
                            style: TextStyle(
                              fontSize: responsiveStore.getFontSize(16),
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          SizedBox(height: responsiveStore.getHeight(1)),
                          // Department Badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: responsiveStore.getWidth(4),
                              vertical: responsiveStore.getHeight(0.75),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(20)),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              student?.department ?? 'Computer Science',
                              style: TextStyle(
                                fontSize: responsiveStore.getFontSize(14),
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Content Section
                Transform.translate(
                  offset: Offset(0, -responsiveStore.getHeight(3)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: responsiveStore.getWidth(4)),
                    child: Column(
                      children: [
                        // Overall Stats Card
                        _buildOverallStatsCard(
                          overallPercentage,
                          allStats.length,
                          totalPresent,
                          totalClasses,
                        ),
                        SizedBox(height: responsiveStore.getHeight(2)),
                        
                        // Academic Info Card
                        _buildInfoCard(
                          title: 'Academic Information',
                          icon: Icons.school,
                          items: [
                            _InfoItem(
                              icon: Icons.badge,
                              label: 'Student ID',
                              value: student?.studentId ?? 'STU001',
                            ),
                            _InfoItem(
                              icon: Icons.business,
                              label: 'Department',
                              value: student?.department ?? 'Computer Science',
                            ),
                            _InfoItem(
                              icon: Icons.calendar_today,
                              label: 'Semester',
                              value: 'Semester ${student?.semester ?? 1}',
                            ),
                            _InfoItem(
                              icon: Icons.book,
                              label: 'Total Courses',
                              value: '${allStats.length}',
                            ),
                          ],
                        ),
                        SizedBox(height: responsiveStore.getHeight(2)),
                        
                        // Contact Info Card
                        _buildInfoCard(
                          title: 'Contact Information',
                          icon: Icons.contact_mail,
                          items: [
                            _InfoItem(
                              icon: Icons.email,
                              label: 'Email',
                              value: student?.email ?? 'student@example.com',
                            ),
                            _InfoItem(
                              icon: Icons.phone,
                              label: 'Phone',
                              value: student?.phone ?? 'Not provided',
                            ),
                          ],
                        ),
                        SizedBox(height: responsiveStore.getHeight(2)),
                        
                        // Quick Actions Card
                        _buildQuickActionsCard(context),
                        SizedBox(height: responsiveStore.getHeight(3)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverallStatsCard(
    double percentage,
    int totalCourses,
    int totalPresent,
    int totalClasses,
  ) {
    Color statusColor = AttendanceColors.presentGreen;
    if (percentage < 65) {
      statusColor = AttendanceColors.criticalRed;
    } else if (percentage < 75) {
      statusColor = AttendanceColors.warningYellow;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: responsiveStore.getHeight(1),
            offset: Offset(0, responsiveStore.getHeight(0.25)),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsiveStore.getHeight(2.5)),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: responsiveStore.getHeight(6),
                height: responsiveStore.getHeight(6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
                ),
                child: Icon(
                  Icons.analytics,
                  color: Colors.white,
                  size: responsiveStore.getIconSize(28),
                ),
              ),
              SizedBox(width: responsiveStore.getWidth(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Performance',
                      style: TextStyle(
                        fontSize: responsiveStore.getFontSize(16),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xff1f2937),
                      ),
                    ),
                    SizedBox(height: responsiveStore.getHeight(0.5)),
                    Text(
                      'Your attendance summary',
                      style: TextStyle(
                        fontSize: responsiveStore.getFontSize(13),
                        color: const Color(0xff6b7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsiveStore.getWidth(3),
                  vertical: responsiveStore.getHeight(1),
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(20)),
                  border: Border.all(
                    color: statusColor.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '${percentage.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(16),
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsiveStore.getHeight(2.5)),
          Row(
            children: [
              _buildStatBox(
                icon: Icons.book,
                label: 'Courses',
                value: '$totalCourses',
                color: const Color(0xff3b82f6),
              ),
              const SizedBox(width: 12),
              _buildStatBox(
                icon: Icons.check_circle,
                label: 'Present',
                value: '$totalPresent',
                color: AttendanceColors.presentGreen,
              ),
              const SizedBox(width: 12),
              _buildStatBox(
                icon: Icons.class_,
                label: 'Total',
                value: '$totalClasses',
                color: const Color(0xff6b7280),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<_InfoItem> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xff3b82f6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xff3b82f6),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1f2937),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...items.map((item) => _buildInfoRow(item)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(_InfoItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              item.icon,
              size: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xff1f2937),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xff3b82f6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.flash_on,
                    color: Color(0xff3b82f6),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1f2937),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              icon: Icons.edit,
              label: 'Edit Profile',
              color: const Color(0xff3b82f6),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfilePage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              icon: Icons.lock,
              label: 'Change Password',
              color: const Color(0xff10b981),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Change password feature coming soon')),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              icon: Icons.logout,
              label: 'Logout',
              color: const Color(0xffef4444),
              onTap: () async {
                await authStore.logout();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('LoginPage');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: color.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;

  _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}
