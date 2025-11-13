import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/utils/attendance_calculator.dart';
import 'package:student_attendance_system/services/pdf_service.dart';
import 'package:student_attendance_system/pages/subject_report_page.dart';
import 'package:student_attendance_system/pages/overall_semester_report_page.dart';
import 'package:student_attendance_system/components/subject_card.dart';
import 'package:student_attendance_system/components/attendance_card.dart';

@NowaGenerated()
class ReportsPage extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const ReportsPage({Key? key}) : super(key: key);

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  VoidCallback? _exportPDFCallback;

  void _setExportCallback(VoidCallback callback) {
    setState(() {
      _exportPDFCallback = callback;
    });
  }

  Future<void> _exportSemesterPDF(BuildContext context) async {
    if (_exportPDFCallback != null) {
      _exportPDFCallback!();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait for the report to load'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);
    
    return Observer(
      builder: (_) => Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff3b82f6),
        title: const Text('Attendance Reports'),
        elevation: 0,
        actions: [
          if (attendanceStore.selectedReportTab == 1)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () => _exportSemesterPDF(context),
              tooltip: 'Export PDF',
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xff3b82f6),
            padding: EdgeInsets.symmetric(horizontal: responsiveStore.getWidth(4)),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => attendanceStore.setReportTab(0),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: responsiveStore.getHeight(1.5)),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: attendanceStore.selectedReportTab == 0
                                ? Colors.white
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Summary',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsiveStore.getFontSize(16),
                            fontWeight: attendanceStore.selectedReportTab == 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => attendanceStore.setReportTab(1),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: responsiveStore.getHeight(1.5)),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: attendanceStore.selectedReportTab == 1
                                ? Colors.white
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Semester',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsiveStore.getFontSize(16),
                            fontWeight: attendanceStore.selectedReportTab == 1
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Observer(
              builder: (_) => attendanceStore.selectedReportTab == 0
                ? _buildSummaryTab()
                : _buildSemesterTab(),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSummaryTab() {
    final allStats = attendanceStore.getAllStats();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: allStats.length,
      itemBuilder: (context, index) {
        final stats = allStats[index];
        
        return Column(
          children: [
            // Reusable AttendanceCard component
            AttendanceCard(
              stats: stats,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SubjectReportPage(
                      subjectName: stats.courseName,
                    ),
                  ),
                );
              },
            ),
            // Action buttons below the card
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 4, bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.picture_as_pdf,
                      label: 'Export PDF',
                      color: const Color(0xff3b82f6),
                      onTap: () async {
                        final pdf = await PdfService.generateCourseReport(
                          stats,
                          authStore.currentStudent?.name ?? 'Student',
                        );
                        await PdfService.printPdf(pdf);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.share,
                      label: 'Share',
                      color: const Color(0xff10b981),
                      onTap: () async {
                        final pdf = await PdfService.generateCourseReport(
                          stats,
                          authStore.currentStudent?.name ?? 'Student',
                        );
                        await PdfService.sharePdf(pdf, '${stats.courseName}_report.pdf');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSemesterTab() {
    // Return the new OverallSemesterReportPage without AppBar
    return OverallSemesterReportPage(
      onExportCallbackReady: _setExportCallback,
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
