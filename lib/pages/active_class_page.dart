import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/services/database_service.dart';
import 'package:intl/intl.dart';

class ActiveClassPage extends StatefulWidget {
  const ActiveClassPage({Key? key}) : super(key: key);

  @override
  State<ActiveClassPage> createState() => _ActiveClassPageState();
}

class _ActiveClassPageState extends State<ActiveClassPage> {
  @override
  void initState() {
    super.initState();
    timetableStore.loadTimetable();
  }

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Mark Attendance',
          style: TextStyle(
            fontSize: responsiveStore.getFontSize(16),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xff3b82f6),
        elevation: 0,
      ),
      body: Observer(
        builder: (_) {
          if (timetableStore.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (timetableStore.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: responsiveStore.getIconSize(64), color: Colors.red),
                  SizedBox(height: responsiveStore.getHeight(2)),
                  Text(
                    'Error: ${timetableStore.error}',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: responsiveStore.getFontSize(14),
                    ),
                  ),
                  SizedBox(height: responsiveStore.getHeight(2)),
                  ElevatedButton(
                    onPressed: () => timetableStore.loadTimetable(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final activeClass = timetableStore.currentActiveClass;
          final nextClass = timetableStore.nextClass;

          return RefreshIndicator(
            onRefresh: () async {
              timetableStore.updateActiveClass();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(responsiveStore.getHeight(2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current Time Card
                  _buildCurrentTimeCard(),
                  SizedBox(height: responsiveStore.getHeight(2.5)),

                  // Active Class Section
                  if (activeClass != null) ...[
                    _buildActiveClassCard(activeClass),
                  ] else ...[
                    _buildNoActiveClassCard(nextClass),
                  ],

                  SizedBox(height: responsiveStore.getHeight(3)),

                  // Today's Schedule
                  _buildTodaySchedule(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrentTimeCard() {
    final now = DateTime.now();
    final timeFormat = DateFormat('hh:mm a');
    final dateFormat = DateFormat('EEEE, MMMM d, yyyy');

    return Container(
      padding: EdgeInsets.all(responsiveStore.getHeight(2.5)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff3b82f6), Color(0xff2563eb)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff3b82f6).withOpacity(0.3),
            blurRadius: responsiveStore.getHeight(1.5),
            offset: Offset(0, responsiveStore.getHeight(0.5)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.access_time, color: Colors.white, size: responsiveStore.getIconSize(24)),
              SizedBox(width: responsiveStore.getWidth(3)),
              Text(
                timeFormat.format(now),
                style: TextStyle(
                  fontSize: responsiveStore.getFontSize(16),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: responsiveStore.getHeight(1)),
          Text(
            dateFormat.format(now),
            style: TextStyle(
              fontSize: responsiveStore.getFontSize(16),
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveClassCard(dynamic activeClass) {
    final now = DateTime.now();
    
    return Observer(
      builder: (_) {
        // Access MobX observable - this will trigger rebuild when attendanceRecords changes
        final isMarked = attendanceStore.isAttendanceMarked(activeClass.id!, now);
        final status = attendanceStore.getAttendanceStatus(activeClass.id!, now);

            return Container(
              padding: EdgeInsets.all(responsiveStore.getHeight(3)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
                border: Border.all(
                  color: AttendanceColors.presentGreen,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AttendanceColors.presentGreen.withOpacity(0.2),
                    blurRadius: responsiveStore.getHeight(1.5),
                    offset: Offset(0, responsiveStore.getHeight(0.5)),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(responsiveStore.getHeight(1.5)),
                        decoration: BoxDecoration(
                          color: AttendanceColors.presentGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
                        ),
                        child: Icon(
                          Icons.class_,
                          color: AttendanceColors.presentGreen,
                          size: responsiveStore.getIconSize(32),
                        ),
                      ),
                      SizedBox(width: responsiveStore.getWidth(4)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ACTIVE CLASS',
                              style: TextStyle(
                                fontSize: responsiveStore.getFontSize(12),
                                fontWeight: FontWeight.bold,
                                color: AttendanceColors.presentGreen,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: responsiveStore.getHeight(0.5)),
                            Text(
                              activeClass.getFullDisplayName(),
                              style: TextStyle(
                                fontSize: responsiveStore.getFontSize(18),
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsiveStore.getHeight(2.5)),
                  
                  // Time and Day Info
                  Row(
                    children: [
                      _buildInfoChip(
                        Icons.schedule,
                        activeClass.getDisplayTime(),
                        Colors.blue,
                      ),
                      SizedBox(width: responsiveStore.getWidth(3)),
                      _buildInfoChip(
                        Icons.calendar_today,
                        activeClass.day,
                        Colors.orange,
                      ),
                    ],
                  ),

                  SizedBox(height: responsiveStore.getHeight(3)),
                  const Divider(),
                  SizedBox(height: responsiveStore.getHeight(2)),

                  // Mark Present Button
                  if (isMarked) ...[
                    Container(
                      padding: EdgeInsets.all(responsiveStore.getHeight(2)),
                      decoration: BoxDecoration(
                        color: status == 'Present'
                            ? AttendanceColors.presentGreen.withOpacity(0.1)
                            : AttendanceColors.absentRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            status == 'Present' ? Icons.check_circle : Icons.cancel,
                            color: status == 'Present'
                                ? AttendanceColors.presentGreen
                                : AttendanceColors.absentRed,
                            size: responsiveStore.getIconSize(32),
                          ),
                          SizedBox(width: responsiveStore.getWidth(4)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Marked as $status',
                                  style: TextStyle(
                                    fontSize: responsiveStore.getFontSize(16),
                                    fontWeight: FontWeight.bold,
                                    color: status == 'Present'
                                        ? AttendanceColors.presentGreen
                                        : AttendanceColors.absentRed,
                                  ),
                                ),
                                SizedBox(height: responsiveStore.getHeight(0.5)),
                                Text(
                                  'Attendance recorded for today',
                                  style: TextStyle(
                                    fontSize: responsiveStore.getFontSize(14),
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      height: responsiveStore.getHeight(7),
                      child: ElevatedButton(
                        onPressed: () => _markPresent(activeClass),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AttendanceColors.presentGreen,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: AttendanceColors.presentGreen.withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, size: responsiveStore.getIconSize(28)),
                            SizedBox(width: responsiveStore.getWidth(3)),
                            Text(
                              'Mark Present',
                              style: TextStyle(
                                fontSize: responsiveStore.getFontSize(16),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
      },
    );
  }

  Widget _buildNoActiveClassCard(dynamic nextClass) {
    return Container(
      padding: EdgeInsets.all(responsiveStore.getHeight(3)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: responsiveStore.getHeight(1.5),
            offset: Offset(0, responsiveStore.getHeight(0.5)),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.event_busy,
            size: responsiveStore.getIconSize(64),
            color: Colors.grey[400],
          ),
          SizedBox(height: responsiveStore.getHeight(2)),
          Text(
            'No Active Class',
            style: TextStyle(
              fontSize: responsiveStore.getFontSize(18),
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: responsiveStore.getHeight(1)),
          Text(
            'You don\'t have any class right now',
            style: TextStyle(
              fontSize: responsiveStore.getFontSize(16),
              color: Colors.grey[600],
            ),
          ),
          if (nextClass != null) ...[
            SizedBox(height: responsiveStore.getHeight(3)),
            const Divider(),
            SizedBox(height: responsiveStore.getHeight(2)),
            Row(
              children: [
                Icon(Icons.upcoming, color: Colors.blue[700], size: responsiveStore.getIconSize(20)),
                SizedBox(width: responsiveStore.getWidth(3)),
                Text(
                  'Next Class:',
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: responsiveStore.getHeight(1.5)),
            Container(
              padding: EdgeInsets.all(responsiveStore.getHeight(2)),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nextClass.getFullDisplayName(),
                    style: TextStyle(
                      fontSize: responsiveStore.getFontSize(18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: responsiveStore.getHeight(1)),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: responsiveStore.getIconSize(16), color: Colors.grey[700]),
                      SizedBox(width: responsiveStore.getWidth(2)),
                      Text(
                        '${nextClass.day} • ${nextClass.getDisplayTime()}',
                        style: TextStyle(
                          fontSize: responsiveStore.getFontSize(14),
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTodaySchedule() {
    return Observer(
      builder: (_) {
        final todayClasses = timetableStore.todayClasses;

        if (todayClasses.isEmpty) {
          return Container(
            padding: EdgeInsets.all(responsiveStore.getHeight(3)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
            ),
            child: Center(
              child: Text(
                'No classes scheduled for today',
                style: TextStyle(
                  fontSize: responsiveStore.getFontSize(16),
                  color: Colors.grey[600],
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Schedule',
              style: TextStyle(
                fontSize: responsiveStore.getFontSize(18),
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: responsiveStore.getHeight(2)),
            ...todayClasses.map((entry) => _buildScheduleItem(entry)),
          ],
        );
      },
    );
  }

  Widget _buildScheduleItem(dynamic entry) {
    final isActive = entry.id == timetableStore.currentActiveClass?.id;

    return Container(
      margin: EdgeInsets.only(bottom: responsiveStore.getHeight(1.5)),
      padding: EdgeInsets.all(responsiveStore.getHeight(2)),
      decoration: BoxDecoration(
        color: isActive ? AttendanceColors.presentGreen.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
        border: Border.all(
          color: isActive ? AttendanceColors.presentGreen : Colors.grey[300]!,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: responsiveStore.getWidth(1),
            height: responsiveStore.getHeight(6),
            decoration: BoxDecoration(
              color: isActive ? AttendanceColors.presentGreen : Colors.blue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: responsiveStore.getWidth(4)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.getFullDisplayName(),
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(16),
                    fontWeight: FontWeight.bold,
                    color: isActive ? AttendanceColors.presentGreen : Colors.black87,
                  ),
                ),
                SizedBox(height: responsiveStore.getHeight(0.5)),
                Text(
                  entry.getDisplayTime(),
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(14),
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: responsiveStore.getWidth(3),
                vertical: responsiveStore.getHeight(0.75),
              ),
              decoration: BoxDecoration(
                color: AttendanceColors.presentGreen,
                borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(20)),
              ),
              child: Text(
                'ACTIVE',
                style: TextStyle(
                  fontSize: responsiveStore.getFontSize(12),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsiveStore.getWidth(3),
        vertical: responsiveStore.getHeight(1),
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: responsiveStore.getIconSize(16), color: color),
          SizedBox(width: responsiveStore.getWidth(1.5)),
          Text(
            label,
            style: TextStyle(
              fontSize: responsiveStore.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _markPresent(dynamic activeClass) async {
    try {
      final studentId = authStore.currentStudent?.id ?? 1;
      final now = DateTime.now();

      await DatabaseService.instance.markAttendanceForClass(
        studentId: studentId,
        courseId: 1, // Default course ID, can be mapped from subject
        timetableEntryId: activeClass.id!,
        date: now,
        status: 'Present',
      );

      // Reload attendance data - this will trigger Observer rebuild
      await attendanceStore.reloadAttendance();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text('Marked present for ${activeClass.subjectName}'),
              ],
            ),
            backgroundColor: AttendanceColors.presentGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
