import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:student_attendance_system/models/timetable_entry.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/main.dart';

class TimetablePage extends StatelessWidget {
  const TimetablePage({Key? key}) : super(key: key);
  
  // Fixed time slots as per requirement
  static const List<Map<String, String>> _timeSlots = [
    {'start': '9:00AM', 'end': '10:00AM', 'display': '9:00AM\n10:00AM'},
    {'start': '10:00AM', 'end': '11:00AM', 'display': '10:00AM\n11:00AM'},
    {'start': '11:10AM', 'end': '12:10PM', 'display': '11:10AM\n12:10PM'},
    {'start': '12:10PM', 'end': '1:20PM', 'display': '12:10PM\n1:20PM\n(Lunch)'},
    {'start': '1:20PM', 'end': '2:20PM', 'display': '1:20PM\n2:20PM'},
    {'start': '2:20PM', 'end': '3:20PM', 'display': '2:20PM\n3:20PM'},
    {'start': '3:20PM', 'end': '4:20PM', 'display': '3:20PM\n4:20PM'},
  ];
  
  static const List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

  int _parseTimeToMinutes(String timeStr) {
    final isPM = timeStr.toUpperCase().contains('PM');
    final cleanTime = timeStr.replaceAll(RegExp(r'[APM\s]'), '');
    final parts = cleanTime.split(':');
    var hour = int.parse(parts[0]);
    final minute = parts.length > 1 ? int.parse(parts[1]) : 0;

    if (isPM && hour != 12) {
      hour += 12;
    } else if (!isPM && hour == 12) {
      hour = 0;
    }

    return hour * 60 + minute;
  }

  // Calculate how many time slots this entry spans
  int _calculateSpan(TimetableEntry entry) {
    final entryStart = _parseTimeToMinutes(entry.startTime);
    final entryEnd = _parseTimeToMinutes(entry.endTime);
    
    int span = 0;
    for (int i = 0; i < _timeSlots.length; i++) {
      final slotStart = _parseTimeToMinutes(_timeSlots[i]['start']!);
      final slotEnd = _parseTimeToMinutes(_timeSlots[i]['end']!);
      
      // Check if this slot is covered by the entry
      if (slotStart >= entryStart && slotEnd <= entryEnd) {
        span++;
      }
    }
    
    return span > 0 ? span : 1;
  }

  // Check if entry starts at this slot
  bool _entryStartsAtSlot(TimetableEntry entry, int slotIndex) {
    final entryStart = _parseTimeToMinutes(entry.startTime);
    final slotStart = _parseTimeToMinutes(_timeSlots[slotIndex]['start']!);
    return entryStart == slotStart;
  }

  // Check if this slot is covered by any entry (for skip logic)
  bool _isSlotCovered(List<TimetableEntry> entries, int slotIndex, Set<int> processedSlots) {
    return processedSlots.contains(slotIndex);
  }

  @override
  Widget build(BuildContext context) {
    // Initialize responsive dimensions
    responsiveStore.updateDimensions(context);
    
    // Load timetable if not loaded
    if (timetableStore.allEntries.isEmpty && !timetableStore.isLoading) {
      timetableStore.loadTimetable();
    }
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Timetable',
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
                  Text('Error: ${timetableStore.error}'),
                  ElevatedButton(
                    onPressed: () => timetableStore.loadTimetable(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          
          return RefreshIndicator(
            onRefresh: () => timetableStore.loadTimetable(),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Column(
                children: [
                  SizedBox(height: responsiveStore.getHeight(2)),
                  _buildTimetableGrid(),
                  SizedBox(height: responsiveStore.getHeight(2)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _buildTimetableGrid() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: responsiveStore.getWidth(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(16)),
        border: Border.all(color: Colors.grey[200]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: responsiveStore.getHeight(1.5),
            offset: Offset(0, responsiveStore.getHeight(0.5)),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            _buildHeaderRow(),
            Container(
              height: 1,
              color: Colors.grey[300],
            ),
            // Data Rows
            ..._days.map((day) => _buildDayRow(day)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Container(
      decoration: BoxDecoration(
        color: AttendanceColors.primaryBlue.withOpacity(0.08),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(responsiveStore.getBorderRadius(16)),
          topRight: Radius.circular(responsiveStore.getBorderRadius(16)),
        ),
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!, width: 2),
        ),
      ),
      child: Row(
        children: [
          // Days column header
          Container(
            width: responsiveStore.getWidth(30), // 30% of screen width
            height: responsiveStore.getHeight(7.5), // 7.5% of screen height
            alignment: Alignment.center,
            child: Text(
              'Days',
              style: TextStyle(
                fontSize: responsiveStore.getFontSize(16),
                fontWeight: FontWeight.bold,
                color: AttendanceColors.darkGray,
              ),
            ),
          ),
          // Time slot headers
          ..._timeSlots.map((slot) => Container(
                width: responsiveStore.getWidth(35), // 35% of screen width
                height: responsiveStore.getHeight(7.5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: Colors.grey[300]!, width: 1),
                  ),
                ),
                child: Text(
                  slot['display']!,
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(12),
                    fontWeight: FontWeight.w600,
                    color: AttendanceColors.mediumGray,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildDayRow(String day) {
    final entries = timetableStore.getEntriesForDay(day);
    final Set<int> processedSlots = {};

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day name
          Container(
            width: responsiveStore.getWidth(30), // 30% of screen width
            height: responsiveStore.getHeight(10), // 10% of screen height
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(
                right: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
            ),
            child: Text(
              day,
              style: TextStyle(
                fontSize: responsiveStore.getFontSize(15),
                fontWeight: FontWeight.w600,
                color: AttendanceColors.darkGray,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Time slot cells
          ...List.generate(_timeSlots.length, (slotIndex) {
            // Skip if this slot is already covered by a multi-block entry
            if (processedSlots.contains(slotIndex)) {
              return const SizedBox.shrink();
            }

            // Find entry that starts at this slot
            TimetableEntry? entry;
            for (final e in entries) {
              if (_entryStartsAtSlot(e, slotIndex)) {
                entry = e;
                break;
              }
            }

            if (entry != null) {
              final span = _calculateSpan(entry);
              // Mark all spanned slots as processed
              for (int i = 0; i < span; i++) {
                processedSlots.add(slotIndex + i);
              }
              return _buildCell(entry, slotIndex, span);
            } else {
              processedSlots.add(slotIndex);
              return _buildEmptyCell();
            }
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyCell() {
    return Container(
      width: responsiveStore.getWidth(35), // 35% of screen width
      height: responsiveStore.getHeight(10),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
      ),
      child: const SizedBox(),
    );
  }

  Widget _buildCell(TimetableEntry entry, int slotIndex, int span) {
    // Determine color based on class type or subject
    Color cellColor = _getSubjectColor(entry.subjectName);

    // Calculate width based on span
    final double cellWidth = responsiveStore.getWidth(35) * span;

    return Container(
      width: cellWidth,
      height: responsiveStore.getHeight(10),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
      ),
      child: Container(
        margin: EdgeInsets.all(responsiveStore.getHeight(0.75)),
        decoration: BoxDecoration(
          color: cellColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(12)),
          border: Border.all(color: cellColor.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: cellColor.withOpacity(0.1),
              blurRadius: responsiveStore.getHeight(0.5),
              offset: Offset(0, responsiveStore.getHeight(0.25)),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              entry.subjectName,
              style: TextStyle(
                fontSize: responsiveStore.getFontSize(14),
                fontWeight: FontWeight.bold,
                color: cellColor.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (entry.classType != null && entry.classType!.isNotEmpty) ...[
              SizedBox(height: responsiveStore.getHeight(0.5)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsiveStore.getWidth(2),
                  vertical: responsiveStore.getHeight(0.25),
                ),
                decoration: BoxDecoration(
                  color: cellColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(responsiveStore.getBorderRadius(6)),
                  border: Border.all(color: cellColor.withOpacity(0.4), width: 1),
                ),
                child: Text(
                  entry.classType!,
                  style: TextStyle(
                    fontSize: responsiveStore.getFontSize(10),
                    fontWeight: FontWeight.w600,
                    color: cellColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getSubjectColor(String subjectName) {
    // Generate consistent colors for subjects - professional palette
    final colors = [
      const Color(0xff2563eb), // Professional Blue
      const Color(0xff059669), // Emerald Green
      const Color(0xffd97706), // Orange
      const Color(0xffdc2626), // Red
      const Color(0xff7c3aed), // Purple
      const Color(0xff0891b2), // Cyan
      const Color(0xffbe185d), // Pink
      const Color(0xff0d9488), // Teal
    ];

    // Use hash code to get consistent color for same subject
    final index = subjectName.hashCode.abs() % colors.length;
    return colors[index];
  }
}
