import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/models/attendance_record.dart';
import 'package:student_attendance_system/utils/attendance_calculator.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';
import 'package:table_calendar/table_calendar.dart';

@NowaGenerated()
class CourseDetailPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const CourseDetailPage({required this.stats, Key? key}) : super(key: key);

  final AttendanceStats stats;

  @override
  State<CourseDetailPage> createState() {
    return _CourseDetailPageState();
  }
}

@NowaGenerated()
class _CourseDetailPageState extends State<CourseDetailPage> {
  late DateTime selectedMonth;
  late DateTime focusedDay;
  DateTime? selectedDay;

  @override
  void initState() {
    super.initState();
    selectedMonth = DateTime.now();
    focusedDay = DateTime.now();
    selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final records = attendanceStore.getAttendanceByMonth(
          widget.stats.courseId,
          selectedMonth.year,
          selectedMonth.month,
        );
        return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff3b82f6),
        title: Text(widget.stats.courseName),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: const Color(0xff3b82f6),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.stats.attendancePercentage.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Attendance',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${widget.stats.presentDays}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              'Present',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${widget.stats.totalClasses}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Table Calendar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: focusedDay,
                  selectedDayPredicate: (day) {
                    return isSameDay(selectedDay, day);
                  },
                  calendarFormat: CalendarFormat.month,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: const Color(0xff3b82f6).withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: Color(0xff3b82f6),
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      this.selectedDay = selectedDay;
                      this.focusedDay = focusedDay;
                    });
                    _showAttendanceDialog(selectedDay);
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      this.focusedDay = focusedDay;
                      selectedMonth = focusedDay;
                    });
                  },
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, date, events) {
                      final record = records.firstWhere(
                        (r) => AttendanceCalculator.isSameDay(r.date, date),
                        orElse: () => AttendanceRecord(
                          id: -1,
                          studentId: 1,
                          courseId: widget.stats.courseId,
                          date: date,
                          status: '',
                        ),
                      );
                      
                      if (record.status.isNotEmpty) {
                        return Positioned(
                          bottom: 1,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AttendanceColors.getStatusColor(record.status),
                            ),
                          ),
                        );
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ),
            // Legend
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AttendanceColors.presentGreen,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('Present'),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AttendanceColors.absentRed,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('Absent'),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AttendanceColors.leaveOrange,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('Leave'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
      },
    );
  }

  void _showAttendanceDialog(DateTime date) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AttendanceCalculator.dateDisplay(date),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.check_circle, color: AttendanceColors.presentGreen),
              title: const Text('Present'),
              onTap: () {
                attendanceStore.markAttendance(
                  widget.stats.courseId,
                  date,
                  'Present',
                );
                Navigator.pop(context);
                setState(() {});
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: AttendanceColors.absentRed),
              title: const Text('Absent'),
              onTap: () {
                attendanceStore.markAttendance(
                  widget.stats.courseId,
                  date,
                  'Absent',
                );
                Navigator.pop(context);
                setState(() {});
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_busy, color: AttendanceColors.leaveOrange),
              title: const Text('Leave'),
              onTap: () {
                attendanceStore.markAttendance(
                  widget.stats.courseId,
                  date,
                  'Leave',
                );
                Navigator.pop(context);
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

}
