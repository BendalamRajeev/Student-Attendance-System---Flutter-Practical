import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';
import 'package:student_attendance_system/models/course.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';

@NowaGenerated()
class SubjectCard extends StatelessWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const SubjectCard({
    required this.course,
    required this.onTap,
    this.stats,
    Key? key,
  });

  final Course course;

  final void Function() onTap;

  final AttendanceStats? stats;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AttendanceColors.goodBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    course.courseCode.substring(0, 2),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AttendanceColors.goodBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.courseName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1f2937),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${course.courseCode} • ${course.instructor}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xff6b7280),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (stats != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Attendance: ${stats?.attendancePercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AttendanceColors.getStatColor(stats!),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (stats != null)
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AttendanceColors.getStatColor(
                      stats!,
                    ).withOpacity(0.1),
                  ),
                  child: Center(
                    child: Text(
                      '${stats?.attendancePercentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AttendanceColors.getStatColor(stats!),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
