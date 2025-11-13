import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/utils/attendance_calculator.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';

@NowaGenerated()
class MarkAttendancePage extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const MarkAttendancePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) => Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff3b82f6),
        title: const Text('Mark Attendance'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xff3b82f6),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Date',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: markAttendanceStore.selectedDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 90),
                      ),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      markAttendanceStore.setDate(picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AttendanceCalculator.dateDisplay(markAttendanceStore.selectedDate),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today,
                          color: Color(0xff3b82f6),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: attendanceStore.courses.length,
              itemBuilder: (context, index) {
                final course = attendanceStore.courses[index];
                final status = markAttendanceStore.selectedStatuses[course.id] ?? 'Present';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.courseName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildStatusButton(
                              'Present',
                              status == 'Present',
                              AttendanceColors.presentGreen,
                              () => markAttendanceStore.setStatus(course.id, 'Present'),
                            ),
                            const SizedBox(width: 8),
                            _buildStatusButton(
                              'Absent',
                              status == 'Absent',
                              AttendanceColors.absentRed,
                              () => markAttendanceStore.setStatus(course.id, 'Absent'),
                            ),
                            const SizedBox(width: 8),
                            _buildStatusButton(
                              'Leave',
                              status == 'Leave',
                              AttendanceColors.leaveOrange,
                              () => markAttendanceStore.setStatus(course.id, 'Leave'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    selectedStatuses.length == attendanceStore.courses.length
                    ? () {
                        for (final dynamic entry in selectedStatuses.entries) {
                          attendanceStore.markAttendance(
                            entry.key,
                            selectedDate,
                            entry.value,
                          );
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Attendance marked successfully!'),
                            backgroundColor: Color(0xff10b981),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff3b82f6),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Submit Attendance',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildStatusButton(
    String label,
    bool selected,
    Color color,
    void Function() onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? color : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: selected ? 2 : 1),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
