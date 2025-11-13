import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/services/database_service.dart';
import 'package:student_attendance_system/services/pdf_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class OverallSemesterReportPage extends StatefulWidget {
  final Function(VoidCallback)? onExportCallbackReady;
  
  const OverallSemesterReportPage({
    Key? key,
    this.onExportCallbackReady,
  }) : super(key: key);

  @override
  State<OverallSemesterReportPage> createState() => _OverallSemesterReportPageState();
}

class _OverallSemesterReportPageState extends State<OverallSemesterReportPage> {
  // For drill-down functionality
  String? _selectedMonth;
  int? _selectedWeek;
  bool _isLoadingRecords = false;
  List<Map<String, dynamic>> _allAttendanceRecords = [];

  @override
  void initState() {
    super.initState();
    _loadAllAttendanceRecords();
    // Register export callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onExportCallbackReady?.call(_exportPDF);
    });
  }

  Future<void> _loadAllAttendanceRecords() async {
    setState(() => _isLoadingRecords = true);
    
    try {
      final studentId = authStore.currentStudent?.id ?? 1;
      final records = await DatabaseService.instance.getAllAttendanceForStudent(studentId);
      
      setState(() {
        _allAttendanceRecords = records;
        _isLoadingRecords = false;
      });
    } catch (e) {
      setState(() => _isLoadingRecords = false);
      print('Error loading attendance records: $e');
    }
  }

  Future<void> _exportPDF() async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final allStats = attendanceStore.getAllStats();
      final studentName = authStore.currentStudent?.name ?? 'Student';
      
      // Calculate totals from database records
      int totalClasses = 0;
      int totalPresent = 0;
      int totalAbsent = 0;
      
      for (final record in _allAttendanceRecords) {
        totalClasses++;
        if (record['status'] == 'Present') {
          totalPresent++;
        } else if (record['status'] == 'Absent') {
          totalAbsent++;
        }
      }
      
      final overallPercentage = totalClasses > 0 
          ? (totalPresent / totalClasses) * 100 
          : 0.0;

      // Generate PDF
      final pdf = await PdfService.generateEnhancedReport(
        studentName: studentName,
        totalClasses: totalClasses,
        totalPresent: totalPresent,
        totalAbsent: totalAbsent,
        overallPercentage: overallPercentage,
        attendanceRecords: _allAttendanceRecords,
        courseStats: allStats,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        // Show PDF
        await PdfService.printPdf(pdf);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PDF generated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
        builder: (_) {
          final allStats = attendanceStore.getAllStats();
          
          // Calculate totals from database records for accuracy
          int totalClasses = 0;
          int totalPresent = 0;
          int totalAbsent = 0;
          
          for (final record in _allAttendanceRecords) {
            totalClasses++;
            if (record['status'] == 'Present') {
              totalPresent++;
            } else if (record['status'] == 'Absent') {
              totalAbsent++;
            }
          }
          
          // Calculate percentage from actual records
          final overallPercentage = totalClasses > 0 
              ? (totalPresent / totalClasses) * 100 
              : 0.0;

          Color percentageColor = AttendanceColors.presentGreen;
          if (overallPercentage < 65) {
            percentageColor = AttendanceColors.criticalRed;
          } else if (overallPercentage < 75) {
            percentageColor = AttendanceColors.warningYellow;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overall Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [percentageColor, percentageColor.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: percentageColor.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Overall Attendance',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${overallPercentage.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$totalPresent out of $totalClasses classes',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatItem('Courses', '${allStats.length}', Icons.book),
                          _buildStatItem('Present', '$totalPresent', Icons.check_circle),
                          _buildStatItem('Absent', '$totalAbsent', Icons.cancel),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Pie Chart - Attendance Distribution
                _buildPieChart(totalPresent, totalAbsent, totalClasses, overallPercentage),

                const SizedBox(height: 20),

                // Trend Chart
                _buildTrendChart(totalPresent, totalAbsent, totalClasses, overallPercentage),

                const SizedBox(height: 20),

                // Subject-wise Breakdown
                Container(
                  padding: const EdgeInsets.all(24),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Subject-wise Breakdown',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...allStats.map((stat) => _buildSubjectBar(stat)),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Monthly Breakdown
                _buildMonthlyBreakdown(),

                const SizedBox(height: 20),

                // Performance Summary
                Container(
                  padding: const EdgeInsets.all(24),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Performance Summary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSummaryRow(
                        'Excellent (≥80%)',
                        allStats.where((s) => s.attendancePercentage >= 80).length,
                        AttendanceColors.excellentGreen,
                      ),
                      _buildSummaryRow(
                        'Good (75-79%)',
                        allStats.where((s) => s.attendancePercentage >= 75 && s.attendancePercentage < 80).length,
                        AttendanceColors.goodGreen,
                      ),
                      _buildSummaryRow(
                        'Warning (65-74%)',
                        allStats.where((s) => s.attendancePercentage >= 65 && s.attendancePercentage < 75).length,
                        AttendanceColors.warningYellow,
                      ),
                      _buildSummaryRow(
                        'Critical (<65%)',
                        allStats.where((s) => s.attendancePercentage < 65).length,
                        AttendanceColors.criticalRed,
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
        Icon(icon, color: Colors.white, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }


  Widget _buildSubjectBar(dynamic stat) {
    final percent = stat.attendancePercentage / 100;
    Color color = AttendanceColors.presentGreen;
    
    if (stat.attendancePercentage < 65) {
      color = AttendanceColors.criticalRed;
    } else if (stat.attendancePercentage < 75) {
      color = AttendanceColors.warningYellow;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  stat.courseName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              Text(
                '${stat.attendancePercentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearPercentIndicator(
            padding: EdgeInsets.zero,
            lineHeight: 16,
            percent: percent,
            backgroundColor: Colors.grey[200],
            progressColor: color,
            barRadius: const Radius.circular(8),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(int totalPresent, int totalAbsent, int totalClasses, double overallPercentage) {
    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance Distribution',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              // Pie Chart
              Expanded(
                flex: 2,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 50,
                          sections: [
                            PieChartSectionData(
                              color: AttendanceColors.presentGreen,
                              value: totalPresent.toDouble(),
                              title: '',
                              radius: 50,
                            ),
                            PieChartSectionData(
                              color: AttendanceColors.absentRed,
                              value: totalAbsent.toDouble(),
                              title: '',
                              radius: 50,
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${overallPercentage.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: overallPercentage >= 75
                                    ? AttendanceColors.presentGreen
                                    : overallPercentage >= 65
                                        ? AttendanceColors.warningYellow
                                        : AttendanceColors.criticalRed,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Overall',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              // Legend
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLegendItem('Present', totalPresent, totalClasses, AttendanceColors.presentGreen),
                    const SizedBox(height: 12),
                    _buildLegendItem('Absent', totalAbsent, totalClasses, AttendanceColors.absentRed),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, int value, int total, Color color) {
    final percent = total > 0 ? (value / total) * 100 : 0.0;
    
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Text(
                '${percent.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendChart(int totalPresent, int totalAbsent, int totalClasses, double overallPercentage) {
    if (_allAttendanceRecords.isEmpty) {
      return const SizedBox.shrink();
    }

    // Group records by date and calculate cumulative percentage
    final Map<DateTime, double> trendData = {};
    
    // Sort records by date
    final sortedRecords = List<Map<String, dynamic>>.from(_allAttendanceRecords);
    sortedRecords.sort((a, b) {
      final dateA = DateTime.parse(a['date'] as String);
      final dateB = DateTime.parse(b['date'] as String);
      return dateA.compareTo(dateB);
    });
    
    int cumulativePresent = 0;
    int cumulativeTotal = 0;
    
    for (final record in sortedRecords) {
      final date = DateTime.parse(record['date'] as String);
      cumulativeTotal++;
      
      if (record['status'] == 'Present') {
        cumulativePresent++;
      }
      
      final percentage = (cumulativePresent / cumulativeTotal) * 100;
      trendData[date] = percentage;
    }
    
    if (trendData.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final spots = trendData.entries.map((entry) {
      final index = trendData.keys.toList().indexOf(entry.key);
      return FlSpot(index.toDouble(), entry.value);
    }).toList();
    
    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.trending_up, size: 20, color: Colors.black87),
              SizedBox(width: 8),
              Text(
                'Attendance Trend',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey[300]!,
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 25,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}%',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: (spots.length / 6).ceilToDouble(),
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < trendData.length) {
                          final date = trendData.keys.elementAt(index);
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              DateFormat('d/M').format(date),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (spots.length - 1).toDouble(),
                minY: 0,
                maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: overallPercentage >= 75
                        ? AttendanceColors.presentGreen
                        : overallPercentage >= 65
                            ? AttendanceColors.warningYellow
                            : AttendanceColors.criticalRed,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        final dotColor = overallPercentage >= 75
                            ? AttendanceColors.presentGreen
                            : overallPercentage >= 65
                                ? AttendanceColors.warningYellow
                                : AttendanceColors.criticalRed;
                        return FlDotCirclePainter(
                          radius: 4,
                          color: dotColor,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: (overallPercentage >= 75
                              ? AttendanceColors.presentGreen
                              : overallPercentage >= 65
                                  ? AttendanceColors.warningYellow
                                  : AttendanceColors.criticalRed)
                          .withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyBreakdown() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.3, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          ),
        );
      },
      child: _selectedWeek != null && _selectedMonth != null
          ? _buildWeekDaysChart()
          : _selectedMonth != null
              ? _buildWeeksChart()
              : _buildMonthsList(),
    );
  }

  Widget _buildMonthsList() {
    // Group records by month
    final Map<String, Map<String, int>> monthlyData = {};

    for (final record in _allAttendanceRecords) {
      final dateStr = record['date'] as String;
      final date = DateTime.parse(dateStr);
      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      
      if (!monthlyData.containsKey(monthKey)) {
        monthlyData[monthKey] = {'present': 0, 'absent': 0};
      }

      if (record['status'] == 'Present') {
        monthlyData[monthKey]!['present'] = (monthlyData[monthKey]!['present'] ?? 0) + 1;
      } else if (record['status'] == 'Absent') {
        monthlyData[monthKey]!['absent'] = (monthlyData[monthKey]!['absent'] ?? 0) + 1;
      }
    }

    if (monthlyData.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedMonths = monthlyData.keys.toList()..sort((a, b) => b.compareTo(a));

    return Container(
      key: const ValueKey('months_list'),
      padding: const EdgeInsets.all(24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Breakdown',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          ...sortedMonths.map((monthKey) {
            final data = monthlyData[monthKey]!;
            final present = data['present'] ?? 0;
            final absent = data['absent'] ?? 0;
            final total = present + absent;
            final percentage = total > 0 ? (present / total) * 100 : 0.0;

            final parts = monthKey.split('-');
            final year = parts[0];
            final month = int.parse(parts[1]);
            final monthNames = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
            final monthName = monthNames[month];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedMonth = monthKey;
                    _selectedWeek = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$monthName $year',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'P: $present | A: $absent',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: percentage >= 75
                              ? AttendanceColors.presentGreen
                              : percentage >= 65
                                  ? AttendanceColors.warningYellow
                                  : AttendanceColors.criticalRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildWeeksChart() {
    final parts = _selectedMonth!.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final monthNames = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final monthName = monthNames[month];

    // Group records by week
    final Map<int, Map<String, int>> weeklyData = {};
    
    for (final record in _allAttendanceRecords) {
      final dateStr = record['date'] as String;
      final date = DateTime.parse(dateStr);
      
      if (date.year == year && date.month == month) {
        final weekNumber = ((date.day - 1) ~/ 7) + 1;
        
        if (!weeklyData.containsKey(weekNumber)) {
          weeklyData[weekNumber] = {'present': 0, 'absent': 0};
        }
        
        if (record['status'] == 'Present') {
          weeklyData[weekNumber]!['present'] = (weeklyData[weekNumber]!['present'] ?? 0) + 1;
        } else if (record['status'] == 'Absent') {
          weeklyData[weekNumber]!['absent'] = (weeklyData[weekNumber]!['absent'] ?? 0) + 1;
        }
      }
    }

    return Container(
      key: ValueKey('weeks_chart_$_selectedMonth'),
      padding: const EdgeInsets.all(24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _selectedMonth = null;
                    _selectedWeek = null;
                  });
                },
              ),
              Text(
                '$monthName $year - Weekly View',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: weeklyData.values.fold<int>(0, (max, data) {
                  final total = (data['present'] ?? 0) + (data['absent'] ?? 0);
                  return total > max ? total : max;
                }).toDouble() + 2,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final weekNumber = groupIndex + 1;
                      final data = weeklyData[weekNumber] ?? {'present': 0, 'absent': 0};
                      final present = data['present'] ?? 0;
                      final absent = data['absent'] ?? 0;
                      
                      return BarTooltipItem(
                        rodIndex == 0 ? '$present' : '$absent',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    if (event is FlTapUpEvent && barTouchResponse != null && barTouchResponse.spot != null) {
                      final weekNumber = barTouchResponse.spot!.touchedBarGroupIndex + 1;
                      setState(() {
                        _selectedWeek = weekNumber;
                      });
                    }
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final weekNum = value.toInt() + 1;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Week $weekNum',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey[300]!,
                      strokeWidth: 1,
                    );
                  },
                ),
                barGroups: List.generate(4, (index) {
                  final weekNumber = index + 1;
                  final data = weeklyData[weekNumber] ?? {'present': 0, 'absent': 0};
                  final present = (data['present'] ?? 0).toDouble();
                  final absent = (data['absent'] ?? 0).toDouble();

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: present > 0 ? present : 0.5,
                        color: AttendanceColors.presentGreen,
                        width: 16,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: absent > 0 ? absent : 0.5,
                        color: AttendanceColors.absentRed,
                        width: 16,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildChartLegend('Present', AttendanceColors.presentGreen),
              const SizedBox(width: 24),
              _buildChartLegend('Absent', AttendanceColors.absentRed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeekDaysChart() {
    final parts = _selectedMonth!.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final monthNames = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final monthName = monthNames[month];

    // Group records by day of week
    final Map<int, Map<String, int>> dailyData = {};
    
    for (final record in _allAttendanceRecords) {
      final dateStr = record['date'] as String;
      final date = DateTime.parse(dateStr);
      
      if (date.year == year && date.month == month) {
        final weekNumber = ((date.day - 1) ~/ 7) + 1;
        
        if (weekNumber == _selectedWeek) {
          final dayOfWeek = date.weekday;
          
          if (!dailyData.containsKey(dayOfWeek)) {
            dailyData[dayOfWeek] = {'present': 0, 'absent': 0};
          }
          
          if (record['status'] == 'Present') {
            dailyData[dayOfWeek]!['present'] = (dailyData[dayOfWeek]!['present'] ?? 0) + 1;
          } else if (record['status'] == 'Absent') {
            dailyData[dayOfWeek]!['absent'] = (dailyData[dayOfWeek]!['absent'] ?? 0) + 1;
          }
        }
      }
    }

    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      key: ValueKey('days_chart_${_selectedMonth}_$_selectedWeek'),
      padding: const EdgeInsets.all(24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _selectedWeek = null;
                  });
                },
              ),
              Text(
                '$monthName $year - Week $_selectedWeek',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: dailyData.values.fold<int>(0, (max, data) {
                  final total = (data['present'] ?? 0) + (data['absent'] ?? 0);
                  return total > max ? total : max;
                }).toDouble() + 2,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final dayOfWeek = groupIndex + 1;
                      final data = dailyData[dayOfWeek] ?? {'present': 0, 'absent': 0};
                      final present = data['present'] ?? 0;
                      final absent = data['absent'] ?? 0;
                      
                      return BarTooltipItem(
                        rodIndex == 0 ? '$present' : '$absent',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final dayIndex = value.toInt();
                        if (dayIndex >= 0 && dayIndex < 7) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              dayNames[dayIndex],
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey[300]!,
                      strokeWidth: 1,
                    );
                  },
                ),
                barGroups: List.generate(7, (index) {
                  final dayOfWeek = index + 1;
                  final data = dailyData[dayOfWeek] ?? {'present': 0, 'absent': 0};
                  final present = (data['present'] ?? 0).toDouble();
                  final absent = (data['absent'] ?? 0).toDouble();

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: present,
                        color: AttendanceColors.presentGreen,
                        width: 12,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: absent,
                        color: AttendanceColors.absentRed,
                        width: 12,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildChartLegend('Present', AttendanceColors.presentGreen),
              const SizedBox(width: 24),
              _buildChartLegend('Absent', AttendanceColors.absentRed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
