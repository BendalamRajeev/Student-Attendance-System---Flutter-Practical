import 'package:flutter/material.dart';
import 'package:student_attendance_system/services/database_service.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';
import 'package:student_attendance_system/services/pdf_service.dart';
import 'package:student_attendance_system/main.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class SubjectReportPage extends StatefulWidget {
  final String subjectName;

  const SubjectReportPage({Key? key, required this.subjectName}) : super(key: key);

  @override
  State<SubjectReportPage> createState() => _SubjectReportPageState();
}

class _SubjectReportPageState extends State<SubjectReportPage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _attendanceRecords = [];
  int _totalClasses = 0;
  int _presentCount = 0;
  int _absentCount = 0;
  double _percentage = 0.0;
  
  // For drill-down functionality
  String? _selectedMonth;
  int? _selectedWeek;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final studentId = authStore.currentStudent?.id ?? 1;
      final records = await DatabaseService.instance.getAttendanceForSubject(
        studentId: studentId,
        subjectName: widget.subjectName,
      );

      int present = 0;
      int absent = 0;

      for (final record in records) {
        if (record['status'] == 'Present') {
          present++;
        } else if (record['status'] == 'Absent') {
          absent++;
        }
      }

      final total = records.length;
      final percentage = total > 0 ? (present / total) * 100 : 0.0;

      setState(() {
        _attendanceRecords = records;
        _totalClasses = total;
        _presentCount = present;
        _absentCount = absent;
        _percentage = percentage;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          '${widget.subjectName} Report',
          style: TextStyle(
            fontSize: responsiveStore.getFontSize(16),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xff3b82f6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: _exportPDF,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsCards(),
                  const SizedBox(height: 20),
                  _buildPieChart(),
                  const SizedBox(height: 20),
                  _buildTrendChart(),
                  const SizedBox(height: 20),
                  _buildMonthlyBreakdown(),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsCards() {
    Color percentageColor = AttendanceColors.presentGreen;
    if (_percentage < 65) {
      percentageColor = AttendanceColors.criticalRed;
    } else if (_percentage < 75) {
      percentageColor = AttendanceColors.warningYellow;
    }

    return Row(
      children: [
        // Overall Attendance Card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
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
                  'Overall',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${_percentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_presentCount/$_totalClasses',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Present Card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AttendanceColors.presentGreen,
                  AttendanceColors.presentGreen.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AttendanceColors.presentGreen.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Present',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$_presentCount',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Classes',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Absent Card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AttendanceColors.absentRed,
                  AttendanceColors.absentRed.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AttendanceColors.absentRed.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Absent',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$_absentCount',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Classes',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPieChart() {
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
                              value: _presentCount.toDouble(),
                              title: '',
                              radius: 50,
                            ),
                            PieChartSectionData(
                              color: AttendanceColors.absentRed,
                              value: _absentCount.toDouble(),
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
                              '${_percentage.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _percentage >= 75
                                    ? AttendanceColors.presentGreen
                                    : _percentage >= 65
                                        ? AttendanceColors.warningYellow
                                        : AttendanceColors.criticalRed,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Attendance',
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
                    _buildLegendItem(
                      'Present',
                      _presentCount,
                      AttendanceColors.presentGreen,
                    ),
                    const SizedBox(height: 12),
                    _buildLegendItem(
                      'Absent',
                      _absentCount,
                      AttendanceColors.absentRed,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, int value, Color color) {
    final percent = _totalClasses > 0 ? (value / _totalClasses) * 100 : 0.0;
    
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

  Widget _buildTrendChart() {
    // Group records by date and calculate cumulative percentage
    final Map<DateTime, double> trendData = {};
    
    // Sort records by date
    final sortedRecords = List<Map<String, dynamic>>.from(_attendanceRecords);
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
                    color: _percentage >= 75
                        ? AttendanceColors.presentGreen
                        : _percentage >= 65
                            ? AttendanceColors.warningYellow
                            : AttendanceColors.criticalRed,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        final dotColor = _percentage >= 75
                            ? AttendanceColors.presentGreen
                            : _percentage >= 65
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
                      color: (_percentage >= 75
                              ? AttendanceColors.presentGreen
                              : _percentage >= 65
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

    for (final record in _attendanceRecords) {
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
    
    for (final record in _attendanceRecords) {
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
    
    for (final record in _attendanceRecords) {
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

      final studentName = authStore.currentStudent?.name ?? 'Student';
      
      // Generate PDF with course-specific data
      final pdf = await PdfService.generateEnhancedReport(
        studentName: studentName,
        totalClasses: _totalClasses,
        totalPresent: _presentCount,
        totalAbsent: _absentCount,
        overallPercentage: _percentage,
        attendanceRecords: _attendanceRecords,
        courseStats: [
          // Create a single course stat for this subject
          AttendanceStats(
            courseId: widget.subjectName.hashCode,
            courseName: widget.subjectName,
            totalClasses: _totalClasses,
            presentDays: _presentCount,
            absentDays: _absentCount,
            leaveDays: 0,
          ),
        ],
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        // Show PDF
        await PdfService.printPdf(pdf);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PDF generated successfully!'),
              backgroundColor: AttendanceColors.presentGreen,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
