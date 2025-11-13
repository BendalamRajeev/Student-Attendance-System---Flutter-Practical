# 🎯 **Semester Report - Charts Implementation Guide**

Due to the large size of the implementation, I'll provide the key methods you need to add to the semester report page.

## ✅ **What Needs to Be Added:**

### **1. Pie Chart Method:**
Add this method to `_OverallSemesterReportPageState`:

```dart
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
```

### **2. Trend Chart Method:**
```dart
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
```

### **3. Monthly Breakdown Method:**
Due to size constraints, copy the `_buildMonthlyBreakdown()`, `_buildMonthsList()`, `_buildWeeksChart()`, `_buildWeekDaysChart()`, and `_buildChartLegend()` methods from `subject_report_page.dart` (lines 516-1043).

These methods are identical except they use `_allAttendanceRecords` instead of `_attendanceRecords`.

---

## 📝 **Steps to Complete:**

1. ✅ Remove the old `_buildCircularIndicator` method (lines 263-301)
2. ✅ Add the three new methods above
3. ✅ Copy the monthly breakdown methods from subject_report_page.dart
4. ✅ Run `flutter pub get`
5. ✅ Run `flutter run`

**Your semester report will now have pie chart, trend chart, and monthly breakdown! 🎉**
