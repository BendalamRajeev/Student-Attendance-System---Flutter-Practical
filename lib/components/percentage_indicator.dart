import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/attendance_colors.dart';

@NowaGenerated()
class PercentageIndicator extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const PercentageIndicator({
    required this.percentage,
    required this.label,
    this.size = 100,
    this.strokeWidth = 8,
    Key? key,
  });

  final double percentage;

  final String label;

  final double size;

  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey[100],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: size / 2 - strokeWidth / 2,
            backgroundColor: Colors.grey[200],
          ),
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: percentage / 100,
              strokeWidth: strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(
                AttendanceColors.getAttendanceColor(percentage),
              ),
              backgroundColor: Colors.grey[300],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff1f2937),
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Color(0xff6b7280)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
