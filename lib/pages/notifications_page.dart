import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/components/alert_banner.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: responsiveStore.getFontSize(16),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AttendanceColors.primaryBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Observer(
        builder: (_) {
          final warningStats = attendanceStore.getWarningStats();
          final criticalStats = warningStats.where((s) => s.isCritical).toList();
          final normalWarnings = warningStats.where((s) => !s.isCritical).toList();

          if (warningStats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: responsiveStore.getHeight(10), // 10% of screen height
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: responsiveStore.getHeight(2)), // 2% of screen height
                  Text(
                    'No Notifications',
                    style: TextStyle(
                      fontSize: responsiveStore.getFontSize(18),
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: responsiveStore.getHeight(1)), // 1% of screen height
                  Text(
                    'Your attendance is looking good!',
                    style: TextStyle(
                      fontSize: responsiveStore.getFontSize(16),
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(responsiveStore.getHeight(2)), // 2% padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Card
                Container(
                  padding: EdgeInsets.all(responsiveStore.getHeight(2.5)), // 2.5% padding
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: criticalStats.isNotEmpty
                          ? [AttendanceColors.criticalRed, AttendanceColors.darkRed]
                          : [AttendanceColors.warningYellow, AttendanceColors.darkOrange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
                    boxShadow: [
                      BoxShadow(
                        color: (criticalStats.isNotEmpty
                                ? AttendanceColors.criticalRed
                                : AttendanceColors.warningYellow)
                            .withOpacity(0.3),
                        blurRadius: responsiveStore.getHeight(1.5),
                        offset: Offset(0, responsiveStore.getHeight(0.5)),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(responsiveStore.getHeight(1.5)),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
                        ),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.white,
                          size: responsiveStore.getIconSize(32), // 32 base size
                        ),
                      ),
                      SizedBox(width: responsiveStore.getWidth(4)), // 4% of screen width
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Attendance Alerts',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${warningStats.length} ${warningStats.length == 1 ? "course needs" : "courses need"} attention',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Critical Alerts
                if (criticalStats.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.error,
                        color: AttendanceColors.criticalRed,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Critical Alerts',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AttendanceColors.criticalRed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${criticalStats.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...criticalStats.map((stat) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildNotificationCard(
                          stat.courseName,
                          stat.attendancePercentage,
                          true,
                          stat.presentDays,
                          stat.totalClasses,
                        ),
                      )),
                  const SizedBox(height: 24),
                ],

                // Warning Alerts
                if (normalWarnings.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber,
                        color: AttendanceColors.warningYellow,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Warnings',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AttendanceColors.warningYellow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${normalWarnings.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...normalWarnings.map((stat) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildNotificationCard(
                          stat.courseName,
                          stat.attendancePercentage,
                          false,
                          stat.presentDays,
                          stat.totalClasses,
                        ),
                      )),
                ],

                const SizedBox(height: 16),

                // Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Maintain at least 75% attendance to avoid academic issues',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    String courseName,
    double percentage,
    bool isCritical,
    int present,
    int total,
  ) {
    final color = isCritical
        ? AttendanceColors.criticalRed
        : AttendanceColors.warningYellow;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isCritical ? Icons.error_outline : Icons.warning_amber_outlined,
              color: color,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  courseName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AttendanceColors.darkGray,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isCritical ? 'Critical Alert' : 'Warning',
                      style: TextStyle(
                        fontSize: 13,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isCritical
                      ? '⚠️ Attendance below 65% - Immediate action required'
                      : '⚡ Attendance below 75% - Attend upcoming classes',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    height: 1.3,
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
