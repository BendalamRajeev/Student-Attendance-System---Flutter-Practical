import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/components/attendance_card.dart';
import 'package:student_attendance_system/pages/course_detail_page.dart';
import 'package:student_attendance_system/pages/subject_detail_page.dart';
import 'package:student_attendance_system/pages/reports_page.dart';
import 'package:student_attendance_system/pages/active_class_page.dart';
import 'package:student_attendance_system/pages/home_page.dart';
import 'package:student_attendance_system/pages/notifications_page.dart';
import 'package:student_attendance_system/pages/timetable_page.dart';
import 'package:student_attendance_system/pages/attendance_records_page.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

@NowaGenerated()
class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize sample data when dashboard loads
    _initializeData();
  }

  Future<void> _initializeData() async {
    // Initialize if courses are empty OR statsCache is empty
    if (attendanceStore.courses.isEmpty || attendanceStore.statsCache.isEmpty) {
      await attendanceStore.initializeSampleData();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);
    
    final pages = [
      _buildHomePage(),
      const ActiveClassPage(),
      const ReportsPage(),
      const HomePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff3b82f6),
        title: const Text(
          'Student Attendance',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          Observer(
            builder: (_) {
              final warningCount = attendanceStore.getWarningStats().length;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsPage(),
                        ),
                      );
                    },
                  ),
                  if (warningCount > 0)
                    Positioned(
                      right: responsiveStore.getWidth(2),
                      top: responsiveStore.getHeight(1),
                      child: Container(
                        padding: EdgeInsets.all(responsiveStore.getHeight(0.5)),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: BoxConstraints(
                          minWidth: responsiveStore.getHeight(2),
                          minHeight: responsiveStore.getHeight(2),
                        ),
                        child: Text(
                          '$warningCount',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsiveStore.getFontSize(10),
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await authStore.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('LoginPage');
              }
            },
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xff3b82f6),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Mark',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage() {
    return Observer(
      builder: (_) {
        // Show loading indicator while data is loading (MobX observable)
        if (attendanceStore.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Color(0xff3b82f6)),
                ),
                SizedBox(height: responsiveStore.getHeight(2)),
                Text(
                  'Loading attendance data...',
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(14),
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        }
        
        // MobX observables - automatically reactive
        final stats = attendanceStore.getAllStats();
        final warningStats = attendanceStore.getWarningStats();
        final overallPercentage = attendanceStore.getOverallAttendancePercentage();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall Attendance Card (Clickable)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AttendanceRecordsPage(),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xff3b82f6),
                        const Color(0xff2563eb),
                      ],
                    ),
                  ),
                  padding: EdgeInsets.all(responsiveStore.getHeight(3)), // 3% padding
                  child: Column(
                  children: [
                    Text(
                      'Welcome, ${authStore.currentStudent?.name ?? "Student"}!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: responsiveStore.getFontSize(16),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: responsiveStore.getHeight(2)),
                    Text(
                      'Overall Attendance',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: responsiveStore.getFontSize(12),
                      ),
                    ),
                    SizedBox(height: responsiveStore.getHeight(2.5)),
                    CircularPercentIndicator(
                      radius: responsiveStore.getHeight(8), // Reduced from 10% to 8%
                      lineWidth: responsiveStore.getHeight(1.2),
                      percent: overallPercentage / 100,
                      center: Text(
                        '${overallPercentage.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: responsiveStore.getFontSize(20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      progressColor: Colors.white,
                      backgroundColor: Colors.white24,
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                    SizedBox(height: responsiveStore.getHeight(3)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(
                          'Courses',
                          stats.length.toString(),
                          Icons.book,
                        ),
                        _buildStatItem(
                          'Good',
                          stats.where((s) => s.isGood).length.toString(),
                          Icons.check_circle,
                        ),
                        _buildStatItem(
                          'Warning',
                          warningStats.length.toString(),
                          Icons.warning,
                        ),
                      ],
                    ),
                    SizedBox(height: responsiveStore.getHeight(1)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Tap to view detailed records',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: responsiveStore.getFontSize(11),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white70,
                          size: 12,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ),

              // Course List
              Padding(
                padding: EdgeInsets.all(responsiveStore.getHeight(2)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'My Courses',
                          style: TextStyle(
                            fontSize: responsiveStore.getFontSize(16),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TimetablePage(),
                              ),
                            );
                          },
                          icon: Icon(Icons.calendar_today, size: responsiveStore.getIconSize(16)),
                          label: Text(
                            'Timetable',
                            style: TextStyle(fontSize: responsiveStore.getFontSize(14)),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff3b82f6),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: responsiveStore.getWidth(3),
                              vertical: responsiveStore.getHeight(1),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(8)),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsiveStore.getHeight(2)),
                    if (stats.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text('No courses available'),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: stats.length,
                        itemBuilder: (context, index) {
                          final stat = stats[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: responsiveStore.getHeight(1.5)),
                            child: AttendanceCard(
                              stats: stat,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SubjectDetailPage(
                                      subjectName: stat.courseName,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: responsiveStore.getIconSize(20)),
        SizedBox(height: responsiveStore.getHeight(0.75)),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: responsiveStore.getFontSize(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: responsiveStore.getHeight(0.25)),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: responsiveStore.getFontSize(11),
          ),
        ),
      ],
    );
  }
}
