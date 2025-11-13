# Student Attendance System

A comprehensive Flutter application for tracking student attendance across multiple courses with analytics, built following industrial best practices.

## 📋 Overview

This attendance tracking system allows students to monitor their attendance across multiple courses with real-time analytics, alerts, and comprehensive reporting features. Built with **MobX** for state management and **SQLite** for data persistence.

## ✨ Features

### Core Functionality
- ✅ **Authentication**: Secure login with student ID and password
- ✅ **Dashboard**: Overview of all courses with attendance percentages
- ✅ **Mark Attendance**: Daily attendance marking (Present, Absent, Leave)
- ✅ **Calendar View**: Interactive calendar with table_calendar package
- ✅ **Analytics**: Real-time attendance statistics and percentages
- ✅ **Alerts**: Automatic warnings when attendance falls below 75%
- ✅ **Reports**: Monthly and semester-wise attendance reports
- ✅ **PDF Export**: Generate and share professional PDF reports
- ✅ **Data Persistence**: SQLite database for local data storage

### Industrial Best Practices
- ✅ **MobX State Management**: Reactive state management with observables and actions
- ✅ **Clean Architecture**: Separation of models, stores, views, widgets, and utils
- ✅ **Reusable Widgets**: AttendanceCard, CalendarView, AlertBanner, etc.
- ✅ **Color Coding**: Intuitive color system (Green: Good, Yellow: Warning, Red: Critical)
- ✅ **Error Handling**: Graceful error handling with snackbars and dialogs
- ✅ **Testing**: Comprehensive unit and widget tests
- ✅ **Theme Consistency**: Consistent UI/UX across the application

## 🏗️ Project Structure

```
lib/
├── components/          # Reusable UI components
│   ├── alert_banner.dart
│   ├── attendance_card.dart
│   ├── calendar_day.dart
│   ├── percentage_indicator.dart
│   ├── status_badge.dart
│   └── subject_card.dart
├── globals/            # Global state management
│   ├── app_state.dart
│   ├── attendance_store.dart  # MobX store for attendance
│   ├── auth_store.dart        # MobX store for authentication
│   └── themes.dart
├── models/             # Data models
│   ├── attendance_record.dart
│   ├── course.dart
│   └── student.dart
├── pages/              # Application screens
│   ├── course_detail_page.dart
│   ├── dashboard_page.dart
│   ├── home_page.dart
│   ├── login_page.dart
│   ├── mark_attendance_page.dart
│   └── reports_page.dart
├── attendance_calculator.dart  # Utility functions
├── attendance_colors.dart      # Color constants
├── attendance_stats.dart       # Statistics model
├── database_service.dart       # SQLite database service
├── pdf_service.dart           # PDF generation service
├── report_generator.dart      # Report generation
└── main.dart                  # Application entry point

test/
├── attendance_calculator_test.dart  # Unit tests
├── attendance_stats_test.dart       # Unit tests
└── widget/
    └── attendance_card_test.dart    # Widget tests
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.2.0 <4.0.0)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or Physical Device

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd student_attendance_system
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate MobX code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application**
   ```bash
   flutter run
   ```

### Test Credentials
- **Student ID**: STU001
- **Password**: password123

Other test accounts:
- STU002 / password123
- STU003 / password123

## 🧪 Testing

### Run all tests
```bash
flutter test
```

### Run specific test files
```bash
flutter test test/attendance_calculator_test.dart
flutter test test/attendance_stats_test.dart
flutter test test/widget/attendance_card_test.dart
```

### Test Coverage
- ✅ Attendance calculation logic
- ✅ Warning and critical status detection
- ✅ Date utilities
- ✅ Percentage calculations
- ✅ Widget rendering
- ✅ User interactions

## 📦 Dependencies

### Core Dependencies
- **mobx**: ^2.3.0+1 - State management
- **flutter_mobx**: ^2.2.0+2 - Flutter bindings for MobX
- **sqflite**: ^2.3.0 - SQLite database
- **table_calendar**: ^3.0.9 - Interactive calendar
- **percent_indicator**: ^4.2.3 - Circular progress indicators
- **pdf**: ^3.10.7 - PDF generation
- **printing**: ^5.11.1 - PDF printing and sharing
- **intl**: ^0.20.2 - Internationalization and date formatting
- **share_plus**: ^7.2.1 - Share functionality

### Dev Dependencies
- **build_runner**: ^2.4.6 - Code generation
- **mobx_codegen**: ^2.6.0+1 - MobX code generator
- **flutter_test** - Testing framework

## 📱 Features in Detail

### 1. Dashboard
- Overall attendance percentage with circular indicator
- List of all enrolled courses
- Quick stats: Total courses, Good attendance, Warnings
- Alert banners for courses below 75% attendance
- Bottom navigation for easy access

### 2. Mark Attendance
- Date picker for selecting attendance date
- Quick status selection (Present/Absent/Leave)
- Batch marking for all courses
- Visual feedback with color-coded buttons

### 3. Course Details
- Interactive table calendar
- Month navigation
- Color-coded attendance markers
- Tap to mark/update attendance
- Attendance statistics display

### 4. Reports
- **Summary Tab**: Individual course reports with export options
- **Semester Tab**: Overall semester statistics
- PDF generation with professional formatting
- Share functionality for reports
- Export and share buttons for each report

### 5. Attendance Calculation
- **Present**: Full credit (100%)
- **Leave**: Half credit (50%)
- **Absent**: No credit (0%)
- Formula: `(Present + Leave * 0.5) / Total * 100`

### 6. Status Thresholds
- **Excellent**: ≥ 80% (Green)
- **Good**: 75-79% (Light Green)
- **Warning**: 65-74% (Yellow/Orange)
- **Critical**: < 65% (Red)

## 🎨 Color Scheme

- **Primary**: Blue (#3b82f6)
- **Present**: Green (#10b981)
- **Absent**: Red (#ef4444)
- **Leave**: Orange (#f59e0b)
- **Warning**: Yellow (#eab308)
- **Critical**: Dark Red (#dc2626)

## 🔧 Development

### Generate MobX Code
When you modify MobX stores, regenerate the code:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Watch Mode (Auto-regenerate)
```bash
flutter pub run build_runner watch
```

### Database
The app uses SQLite for local data persistence. Database file: `attendance.db`

Tables:
- `students` - Student information
- `courses` - Course details
- `attendance_records` - Attendance records

## 📄 License

This project is created for educational purposes as part of Flutter Workshop 2025.

## 👥 Team

Team 5 - Student Attendance System

## 🙏 Acknowledgments

- Flutter Team for the amazing framework
- MobX team for reactive state management
- All package maintainers for their excellent work

---

**Built with ❤️ using Flutter**
