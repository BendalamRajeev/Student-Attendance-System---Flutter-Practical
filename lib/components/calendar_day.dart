import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/attendance_colors.dart';

@NowaGenerated()
class CalendarDay extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const CalendarDay({
    required this.date,
    this.status,
    required this.onTap,
    this.isSelected = false,
    Key? key,
  });

  final DateTime date;

  final String? status;

  final void Function() onTap;

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? AttendanceColors.goodBlue.withOpacity(0.2) : null,
          border: Border.all(
            color: isSelected ? AttendanceColors.goodBlue : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              date.day.toString(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xff1f2937),
              ),
            ),
            const SizedBox(height: 4),
            if (status != null)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AttendanceColors.getStatusColor(status!),
                ),
              )
            else
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xffe5e7eb),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
