import 'package:flutter/material.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';

@NowaGenerated()
class AlertBanner extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const AlertBanner({
    this.stats,
    this.message,
    this.type = 'warning',
    Key? key,
  }) : super(key: key);

  final AttendanceStats? stats;
  final String? message;
  final String type;

  @override
  Widget build(BuildContext context) {
    // If stats provided, check if warning/critical
    if (stats != null && !stats!.isWarning && !stats!.isCritical) {
      return const SizedBox.shrink();
    }
    
    final isCritical = type == 'critical' || (stats?.isCritical ?? false);
    final backgroundColor = isCritical
        ? const Color(0xfffee2e2)
        : const Color(0xfffef3c7);
    final iconColor = isCritical
        ? AttendanceColors.criticalRed
        : const Color(0xffd97706);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: iconColor, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(
            isCritical ? Icons.error_outline : Icons.warning_amber,
            color: iconColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCritical ? 'Critical Alert!' : 'Attendance Warning',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
                Text(
                  message ??
                      (isCritical
                          ? 'Attendance is below 65%. Immediate action required!'
                          : 'Your attendance is approaching critical level.'),
                  style: TextStyle(
                    fontSize: 12,
                    color: iconColor.withOpacity(0.8),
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
