import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:intl/intl.dart';
import 'package:student_attendance_system/services/database_service.dart';
import 'package:student_attendance_system/main.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';

class AttendanceRecordsPage extends StatefulWidget {
  const AttendanceRecordsPage({Key? key}) : super(key: key);

  @override
  State<AttendanceRecordsPage> createState() => _AttendanceRecordsPageState();
}

class _AttendanceRecordsPageState extends State<AttendanceRecordsPage> {
  DateTime fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime toDate = DateTime.now();
  bool showCourseName = true;
  bool isLoading = false;
  
  List<DateTime> dateRange = [];
  Map<String, Map<String, String>> attendanceData = {};
  
  // Time slots (1-hour each, accounting for 10-min break at 11:00)
  final List<Map<String, String>> timeSlots = [
    {'start': '09:00', 'end': '10:00'},
    {'start': '10:00', 'end': '11:00'},
    {'start': '11:10', 'end': '12:10'}, // After 10-min break
    {'start': '13:20', 'end': '14:20'},
    {'start': '14:20', 'end': '15:20'},
    {'start': '15:20', 'end': '16:20'},
  ];

  @override
  void initState() {
    super.initState();
    _loadAttendanceData();
  }

  Future<void> _loadAttendanceData() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Generate date range
      dateRange = _generateDateRange(fromDate, toDate);
      
      // Load attendance records from database
      final studentId = authStore.currentStudent?.id ?? 1;
      final records = await DatabaseService.instance.getAllAttendanceForStudent(studentId);
      
      print('📊 Attendance Records Page - Loading data');
      print('Student ID: $studentId');
      print('Total records fetched: ${records.length}');
      print('Date range: ${DateFormat('dd/MM/yyyy').format(fromDate)} to ${DateFormat('dd/MM/yyyy').format(toDate)}');
      
      // Organize data by date and time slot
      attendanceData.clear();
      
      for (final record in records) {
        final date = DateTime.parse(record['date'] as String);
        
        // Only include dates within the selected range
        if (date.isBefore(fromDate) || date.isAfter(toDate.add(const Duration(days: 1)))) {
          continue;
        }
        
        final dateKey = DateFormat('dd/MM').format(date);
        final status = record['status'] as String;
        final subject = record['subject_name'] as String? ?? 'Unknown';
        
        // Get time from timetable entry
        final timeStart = record['start_time'] as String?;
        final timeEnd = record['end_time'] as String?;
        
        print('  Record: $dateKey - $subject - $status - $timeStart to $timeEnd');
        
        if (timeStart != null && timeEnd != null) {
          // Split the class time into hourly slots
          final slots = _splitIntoHourlySlots(timeStart, timeEnd);
          
          print('    Split into ${slots.length} slots: ${slots.map((s) => '${s['start']}-${s['end']}').join(', ')}');
          
          // Mark attendance for each hourly slot
          for (final slot in slots) {
            final slotKey = '${slot['start']}-${slot['end']}';
            final key = '$dateKey-$slotKey';
            
            // Store attendance for this specific hour
            attendanceData[key] = {
              'status': status,
              'subject': subject,
            };
          }
        }
      }
      
      print('Total attendance entries stored: ${attendanceData.length}');
    } catch (e) {
      print('Error loading attendance: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Split a class time range into hourly slots based on predefined time slots
  List<Map<String, String>> _splitIntoHourlySlots(String startTime, String endTime) {
    final List<Map<String, String>> result = [];
    
    try {
      final start = _parseTime(startTime);
      final end = _parseTime(endTime);
      
      // Find all time slots that fall within this class time
      for (final slot in timeSlots) {
        final slotStart = _parseTime(slot['start']!);
        final slotEnd = _parseTime(slot['end']!);
        
        // Check if this slot overlaps with the class time
        // A slot is included if:
        // - Slot starts before class ends AND
        // - Slot ends after class starts
        if (slotStart.isBefore(end) && slotEnd.isAfter(start)) {
          result.add(slot);
        }
      }
    } catch (e) {
      print('Error splitting time slots: $e');
    }
    
    return result;
  }

  DateTime _parseTime(String time) {
    try {
      // Remove spaces and convert to uppercase
      time = time.trim().toUpperCase();
      
      // Check if it's 12-hour format (contains AM/PM)
      bool isPM = time.contains('PM');
      bool isAM = time.contains('AM');
      
      // Remove AM/PM
      time = time.replaceAll('AM', '').replaceAll('PM', '').trim();
      
      // Split by colon
      final parts = time.split(':');
      int hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      
      // Convert 12-hour to 24-hour format
      if (isAM || isPM) {
        if (isPM && hour != 12) {
          hour += 12; // Convert PM to 24-hour (except 12 PM)
        } else if (isAM && hour == 12) {
          hour = 0; // Convert 12 AM to 00:00
        }
      }
      
      return DateTime(2000, 1, 1, hour, minute);
    } catch (e) {
      print('Error parsing time: $time - $e');
      return DateTime(2000, 1, 1, 9, 0); // Default to 9:00
    }
  }

  List<DateTime> _generateDateRange(DateTime start, DateTime end) {
    final List<DateTime> dates = [];
    DateTime current = start;
    
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    
    return dates;
  }

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate ? fromDate : toDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        if (isFromDate) {
          fromDate = picked;
          if (fromDate.isAfter(toDate)) {
            toDate = fromDate;
          }
        } else {
          toDate = picked;
          if (toDate.isBefore(fromDate)) {
            fromDate = toDate;
          }
        }
      });
      _loadAttendanceData();
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return AttendanceColors.presentGreen;
      case 'absent':
        return AttendanceColors.absentRed;
      case 'leave':
        return AttendanceColors.warningYellow;
      default:
        return AttendanceColors.neutralGray;
    }
  }

  String _getStatusInitial(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return 'P';
      case 'absent':
        return 'A';
      case 'leave':
        return 'L';
      default:
        return '?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xff3b82f6),
        title: const Text(
          'Attendance Records',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Filters Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Date Range Row
                Row(
                  children: [
                    // From Date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'From Date:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff6b7280),
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _selectDate(context, true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('dd/MM/yyyy').format(fromDate),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const Icon(Icons.calendar_today, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // To Date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'To Date:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xff6b7280),
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _selectDate(context, false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('dd/MM/yyyy').format(toDate),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const Icon(Icons.calendar_today, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Show Course Name Toggle
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Show Course Name',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Switch(
                        value: showCourseName,
                        onChanged: (value) {
                          setState(() {
                            showCourseName = value;
                          });
                        },
                        activeColor: const Color(0xff3b82f6),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Search Button
                ElevatedButton(
                  onPressed: _loadAttendanceData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff3b82f6),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Search',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Header with month/year info
          if (!isLoading && dateRange.isNotEmpty)
            Container(
              color: const Color(0xffbfdbfe),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  'Attendance Records in ${DateFormat('MMMM yyyy').format(fromDate)} ( PP : Theory PR : Practical TUT : Tutorial )',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xff1e40af),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          // Attendance Grid
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: _buildAttendanceTable(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceTable() {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Table(
        border: TableBorder.all(color: Colors.grey[300]!, width: 1),
        defaultColumnWidth: const IntrinsicColumnWidth(),
        columnWidths: {
          0: const FixedColumnWidth(120), // Fixed width for time column
        },
        children: [
          // Header Row - Dates
          TableRow(
            decoration: const BoxDecoration(color: Color(0xfff3f4f6)),
            children: [
              _buildHeaderCell('Lecture Timings', isFirst: true),
              ...dateRange.map((date) => _buildHeaderCell(
                    DateFormat('dd/MM').format(date),
                  )),
            ],
          ),
          // Data Rows - Time Slots
          ...timeSlots.map((slot) => _buildTimeSlotRow(slot)),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text, {bool isFirst = false}) {
    return Container(
      padding: const EdgeInsets.all(8),
      constraints: BoxConstraints(
        minWidth: isFirst ? 120 : 80,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xff1f2937),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  TableRow _buildTimeSlotRow(Map<String, String> slot) {
    return TableRow(
      children: [
        // Time slot label
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            border: Border(right: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Text(
            '${slot['start']} to ${slot['end']}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        // Attendance cells for each date
        ...dateRange.map((date) {
          final dateKey = DateFormat('dd/MM').format(date);
          final slotKey = '${slot['start']}-${slot['end']}';
          final key = '$dateKey-$slotKey';
          final data = attendanceData[key];
          
          return _buildAttendanceCell(data);
        }),
      ],
    );
  }

  Widget _buildAttendanceCell(Map<String, String>? data) {
    if (data == null) {
      return Container(
        constraints: const BoxConstraints(minWidth: 80, minHeight: 60),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
        ),
      );
    }

    final status = data['status'] ?? '';
    final subject = data['subject'] ?? '';
    final color = _getStatusColor(status);
    final initial = _getStatusInitial(status);

    return Container(
      constraints: const BoxConstraints(minWidth: 80, minHeight: 60),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Center(
        child: showCourseName
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subject,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              )
            : Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
