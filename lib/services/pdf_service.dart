import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';
import 'package:student_attendance_system/utils/attendance_calculator.dart';
import 'package:intl/intl.dart';

class PdfService {
  /// Generate a PDF report for a single course
  static Future<pw.Document> generateCourseReport(
    AttendanceStats stats,
    String studentName,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue700,
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Attendance Report',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      stats.courseName,
                      style: const pw.TextStyle(
                        fontSize: 18,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Student Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Student: $studentName',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Date: ${DateFormat('MMM dd, yyyy').format(DateTime.now())}',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Attendance Summary
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Attendance Summary',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 12),
                    _buildSummaryRow('Total Classes', '${stats.totalClasses}'),
                    _buildSummaryRow('Present Days', '${stats.presentDays}'),
                    _buildSummaryRow('Absent Days', '${stats.absentDays}'),
                    _buildSummaryRow('Leave Days', '${stats.leaveDays}'),
                    pw.Divider(thickness: 2),
                    _buildSummaryRow(
                      'Attendance Percentage',
                      '${stats.attendancePercentage.toStringAsFixed(2)}%',
                      isBold: true,
                    ),
                    _buildSummaryRow(
                      'Status',
                      AttendanceCalculator.getAttendanceStatus(
                        stats.attendancePercentage,
                      ),
                      isBold: true,
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Performance Indicator
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: _getStatusColor(stats),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(
                      '${stats.attendancePercentage.toStringAsFixed(1)}%',
                      style: pw.TextStyle(
                        fontSize: 32,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              ),

              pw.Spacer(),

              // Footer
              pw.Divider(),
              pw.Text(
                'Generated by Student Attendance System',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  /// Generate a comprehensive semester report
  static Future<pw.Document> generateSemesterReport(
    List<AttendanceStats> allStats,
    String studentName,
  ) async {
    final pdf = pw.Document();
    final overallPercentage = allStats.isEmpty
        ? 0.0
        : allStats.map((s) => s.attendancePercentage).reduce((a, b) => a + b) /
            allStats.length;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue700,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Semester Attendance Report',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    studentName,
                    style: const pw.TextStyle(
                      fontSize: 16,
                      color: PdfColors.white,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Overall Summary
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Overall Attendance',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '${overallPercentage.toStringAsFixed(2)}%',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue700,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Total Courses: ${allStats.length}'),
                      pw.Text(
                        'Good: ${allStats.where((s) => s.isGood).length}',
                      ),
                      pw.Text(
                        'Warning: ${allStats.where((s) => s.isWarning).length}',
                      ),
                      pw.Text(
                        'Critical: ${allStats.where((s) => s.isCritical).length}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Course-wise breakdown
            pw.Text(
              'Course-wise Breakdown',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),

            // Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              children: [
                // Header row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.grey300,
                  ),
                  children: [
                    _buildTableCell('Course', isHeader: true),
                    _buildTableCell('Present', isHeader: true),
                    _buildTableCell('Absent', isHeader: true),
                    _buildTableCell('Leave', isHeader: true),
                    _buildTableCell('Total', isHeader: true),
                    _buildTableCell('%', isHeader: true),
                  ],
                ),
                // Data rows
                ...allStats.map((stat) {
                  return pw.TableRow(
                    children: [
                      _buildTableCell(stat.courseName),
                      _buildTableCell('${stat.presentDays}'),
                      _buildTableCell('${stat.absentDays}'),
                      _buildTableCell('${stat.leaveDays}'),
                      _buildTableCell('${stat.totalClasses}'),
                      _buildTableCell(
                        '${stat.attendancePercentage.toStringAsFixed(1)}%',
                      ),
                    ],
                  );
                }),
              ],
            ),

            pw.SizedBox(height: 20),

            // Footer
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Generated: ${DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now())}',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
                pw.Text(
                  'Student Attendance System',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static PdfColor _getStatusColor(AttendanceStats stats) {
    if (stats.isGood) {
      return PdfColors.green700;
    } else if (stats.isWarning) {
      return PdfColors.orange700;
    } else {
      return PdfColors.red700;
    }
  }

  /// Print or share the PDF
  static Future<void> printPdf(pw.Document pdf) async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  /// Share the PDF
  static Future<void> sharePdf(pw.Document pdf, String filename) async {
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: filename,
    );
  }

  /// Generate enhanced report with visualizations
  static Future<pw.Document> generateEnhancedReport({
    required String studentName,
    required int totalClasses,
    required int totalPresent,
    required int totalAbsent,
    required double overallPercentage,
    required List<Map<String, dynamic>> attendanceRecords,
    required List<AttendanceStats> courseStats,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Header
            _buildPdfHeader(studentName),
            pw.SizedBox(height: 30),

            // Overall Attendance Cards
            _buildOverallCards(totalClasses, totalPresent, totalAbsent, overallPercentage),
            pw.SizedBox(height: 30),

            // Pie Chart
            _buildPieChart(totalPresent, totalAbsent, overallPercentage),
            pw.SizedBox(height: 30),

            // Trend Graph
            _buildTrendGraph(attendanceRecords, overallPercentage),
            pw.SizedBox(height: 30),

            // Monthly Breakdown Table
            _buildMonthlyBreakdownTable(attendanceRecords),
            pw.SizedBox(height: 20),

            // Course-wise Table
            _buildCourseTable(courseStats),
            
            pw.SizedBox(height: 20),
            
            // Footer
            _buildPdfFooter(),
          ];
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildPdfHeader(String studentName) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue700,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Attendance Report',
            style: pw.TextStyle(
              fontSize: 28,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Student: $studentName',
            style: const pw.TextStyle(
              fontSize: 16,
              color: PdfColors.white,
            ),
          ),
          pw.Text(
            'Generated: ${DateFormat('MMM dd, yyyy').format(DateTime.now())}',
            style: const pw.TextStyle(
              fontSize: 12,
              color: PdfColors.white,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildOverallCards(
    int totalClasses,
    int totalPresent,
    int totalAbsent,
    double overallPercentage,
  ) {
    final statusColor = overallPercentage >= 75
        ? PdfColors.green700
        : overallPercentage >= 65
            ? PdfColors.orange700
            : PdfColors.red700;

    return pw.Row(
      children: [
        // Overall Card
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: statusColor,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              children: [
                pw.Text(
                  'Overall',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  '${overallPercentage.toStringAsFixed(1)}%',
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  '$totalPresent/$totalClasses',
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 16),
        // Present Card
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.green700,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              children: [
                pw.Text(
                  'Present',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  '$totalPresent',
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Classes',
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 16),
        // Absent Card
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.red700,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              children: [
                pw.Text(
                  'Absent',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  '$totalAbsent',
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Classes',
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildPieChart(
    int totalPresent,
    int totalAbsent,
    double overallPercentage,
  ) {
    final total = totalPresent + totalAbsent;
    final presentAngle = total > 0 ? (totalPresent / total) * 360 : 0.0;
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Attendance Distribution',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              // Pie Chart representation
              pw.Container(
                width: 150,
                height: 150,
                child: pw.Stack(
                  children: [
                    // Present segment
                    pw.Container(
                      width: 150,
                      height: 150,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        color: PdfColors.green700,
                      ),
                    ),
                    // Absent segment overlay (simplified)
                    if (totalAbsent > 0)
                      pw.Positioned(
                        right: 0,
                        child: pw.Container(
                          width: 75,
                          height: 150,
                          decoration: const pw.BoxDecoration(
                            color: PdfColors.red700,
                          ),
                        ),
                      ),
                    // Center percentage
                    pw.Center(
                      child: pw.Container(
                        width: 80,
                        height: 80,
                        decoration: const pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          color: PdfColors.white,
                        ),
                        child: pw.Center(
                          child: pw.Text(
                            '${overallPercentage.toStringAsFixed(1)}%',
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Legend
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildLegendItem('Present', totalPresent, PdfColors.green700),
                  pw.SizedBox(height: 8),
                  _buildLegendItem('Absent', totalAbsent, PdfColors.red700),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildLegendItem(String label, int value, PdfColor color) {
    return pw.Row(
      children: [
        pw.Container(
          width: 16,
          height: 16,
          decoration: pw.BoxDecoration(
            color: color,
            borderRadius: pw.BorderRadius.circular(4),
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Text(
          '$label: $value',
          style: const pw.TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  static pw.Widget _buildTrendGraph(
    List<Map<String, dynamic>> attendanceRecords,
    double overallPercentage,
  ) {
    if (attendanceRecords.isEmpty) {
      return pw.SizedBox.shrink();
    }

    // Sort records by date
    final sortedRecords = List<Map<String, dynamic>>.from(attendanceRecords);
    sortedRecords.sort((a, b) {
      final dateA = DateTime.parse(a['date'] as String);
      final dateB = DateTime.parse(b['date'] as String);
      return dateA.compareTo(dateB);
    });

    // Calculate cumulative percentages
    int cumulativePresent = 0;
    int cumulativeTotal = 0;
    final trendPoints = <Map<String, dynamic>>[];

    for (final record in sortedRecords) {
      cumulativeTotal++;
      if (record['status'] == 'Present') {
        cumulativePresent++;
      }
      final percentage = (cumulativePresent / cumulativeTotal) * 100;
      trendPoints.add({
        'date': DateTime.parse(record['date'] as String),
        'percentage': percentage,
      });
    }

    final lineColor = overallPercentage >= 75
        ? PdfColors.green700
        : overallPercentage >= 65
            ? PdfColors.orange700
            : PdfColors.red700;

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Attendance Trend',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            height: 150,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Stack(
              children: [
                // Grid lines
                pw.Positioned.fill(
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: List.generate(5, (i) {
                      return pw.Container(
                        height: 1,
                        color: PdfColors.grey200,
                      );
                    }),
                  ),
                ),
                // Y-axis labels
                pw.Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('100%', style: const pw.TextStyle(fontSize: 8)),
                      pw.Text('75%', style: const pw.TextStyle(fontSize: 8)),
                      pw.Text('50%', style: const pw.TextStyle(fontSize: 8)),
                      pw.Text('25%', style: const pw.TextStyle(fontSize: 8)),
                      pw.Text('0%', style: const pw.TextStyle(fontSize: 8)),
                    ],
                  ),
                ),
                // Trend line representation
                pw.Positioned(
                  left: 40,
                  right: 10,
                  top: 10,
                  bottom: 10,
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      gradient: pw.LinearGradient(
                        begin: pw.Alignment.bottomCenter,
                        end: pw.Alignment.topCenter,
                        colors: [
                          lineColor.shade(0.7),
                          lineColor.shade(0.3),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(
              'Cumulative attendance percentage over time',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildMonthlyBreakdownTable(
    List<Map<String, dynamic>> attendanceRecords,
  ) {
    // Group by month
    final Map<String, Map<String, int>> monthlyData = {};

    for (final record in attendanceRecords) {
      final date = DateTime.parse(record['date'] as String);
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

    final sortedMonths = monthlyData.keys.toList()..sort((a, b) => b.compareTo(a));

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Monthly Breakdown',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400),
            children: [
              // Header
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _buildTableCell('Month', isHeader: true),
                  _buildTableCell('Present', isHeader: true),
                  _buildTableCell('Absent', isHeader: true),
                  _buildTableCell('Total', isHeader: true),
                  _buildTableCell('Percentage', isHeader: true),
                ],
              ),
              // Data rows
              ...sortedMonths.map((monthKey) {
                final data = monthlyData[monthKey]!;
                final present = data['present'] ?? 0;
                final absent = data['absent'] ?? 0;
                final total = present + absent;
                final percentage = total > 0 ? (present / total) * 100 : 0.0;

                final parts = monthKey.split('-');
                final year = parts[0];
                final month = int.parse(parts[1]);
                final monthNames = [
                  '',
                  'Jan',
                  'Feb',
                  'Mar',
                  'Apr',
                  'May',
                  'Jun',
                  'Jul',
                  'Aug',
                  'Sep',
                  'Oct',
                  'Nov',
                  'Dec'
                ];
                final monthName = '${monthNames[month]} $year';

                return pw.TableRow(
                  children: [
                    _buildTableCell(monthName),
                    _buildTableCell('$present'),
                    _buildTableCell('$absent'),
                    _buildTableCell('$total'),
                    _buildTableCell('${percentage.toStringAsFixed(1)}%'),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildCourseTable(List<AttendanceStats> courseStats) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Course-wise Breakdown',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400),
            children: [
              // Header
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _buildTableCell('Course', isHeader: true),
                  _buildTableCell('Present', isHeader: true),
                  _buildTableCell('Absent', isHeader: true),
                  _buildTableCell('Total', isHeader: true),
                  _buildTableCell('%', isHeader: true),
                ],
              ),
              // Data rows
              ...courseStats.map((stat) {
                return pw.TableRow(
                  children: [
                    _buildTableCell(stat.courseName),
                    _buildTableCell('${stat.presentDays}'),
                    _buildTableCell('${stat.absentDays}'),
                    _buildTableCell('${stat.totalClasses}'),
                    _buildTableCell('${stat.attendancePercentage.toStringAsFixed(1)}%'),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 20),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey400),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Generated by Student Attendance System',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.Text(
            DateFormat('MMM dd, yyyy HH:mm').format(DateTime.now()),
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }
}
