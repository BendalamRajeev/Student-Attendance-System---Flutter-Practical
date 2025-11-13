import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_attendance_system/components/attendance_card.dart';
import 'package:student_attendance_system/utils/attendance_stats.dart';

void main() {
  group('AttendanceCard Widget Tests', () {
    testWidgets('displays course name correctly', (WidgetTester tester) async {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Data Structures',
        totalClasses: 20,
        presentDays: 16,
        absentDays: 4,
        leaveDays: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceCard(
              stats: stats,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Data Structures'), findsOneWidget);
    });

    testWidgets('displays attendance percentage', (WidgetTester tester) async {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 16,
        absentDays: 4,
        leaveDays: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceCard(
              stats: stats,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('80%'), findsOneWidget);
    });

    testWidgets('displays present/total classes', (WidgetTester tester) async {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 16,
        absentDays: 4,
        leaveDays: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceCard(
              stats: stats,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('16/20 Present'), findsOneWidget);
    });

    testWidgets('displays all attendance counts', (WidgetTester tester) async {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 15,
        absentDays: 3,
        leaveDays: 2,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceCard(
              stats: stats,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('15'), findsOneWidget); // Present count
      expect(find.text('3'), findsOneWidget);  // Absent count
      expect(find.text('2'), findsOneWidget);  // Leave count
    });

    testWidgets('card is tappable', (WidgetTester tester) async {
      bool tapped = false;
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 16,
        absentDays: 4,
        leaveDays: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceCard(
              stats: stats,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AttendanceCard));
      await tester.pump();

      expect(tapped, true);
    });

    testWidgets('shows progress indicator', (WidgetTester tester) async {
      const stats = AttendanceStats(
        courseId: 1,
        courseName: 'Test Course',
        totalClasses: 20,
        presentDays: 16,
        absentDays: 4,
        leaveDays: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceCard(
              stats: stats,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });
  });
}
