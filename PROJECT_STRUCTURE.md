# 📁 **Project Structure - Reorganized**

## 🎯 **New Clean Structure:**

```
lib/
├── stores/                          # ✨ MobX Stores (State Management)
│   ├── attendance_store.dart
│   ├── attendance_store.g.dart
│   ├── auth_store.dart
│   ├── auth_store.g.dart
│   ├── timetable_store.dart
│   ├── timetable_store.g.dart
│   ├── responsive_store.dart
│   ├── responsive_store.g.dart
│   ├── subject_detail_store.dart
│   ├── subject_detail_store.g.dart
│   ├── mark_attendance_store.dart
│   ├── mark_attendance_store.g.dart
│   ├── course_detail_store.dart
│   └── course_detail_store.g.dart
│
├── models/                          # 📦 Data Models
│   ├── student.dart
│   ├── course.dart
│   ├── attendance_record.dart
│   └── timetable_entry.dart
│
├── pages/                           # 📱 UI Pages/Screens
│   ├── login_page.dart
│   ├── dashboard_page.dart
│   ├── home_page.dart
│   ├── active_class_page.dart
│   ├── timetable_page.dart
│   ├── reports_page.dart
│   ├── notifications_page.dart
│   ├── mark_attendance_page.dart
│   ├── subject_detail_page.dart
│   ├── subject_report_page.dart
│   ├── course_detail_page.dart
│   ├── edit_profile_page.dart
│   └── overall_semester_report_page.dart
│
├── components/                      # 🧩 Reusable UI Components
│   ├── attendance_card.dart
│   └── subject_card.dart
│
├── services/                        # 🔧 Services
│   ├── database_service.dart
│   ├── pdf_service.dart
│   └── auto_absent_service.dart
│
├── utils/                           # 🛠️ Utilities & Helpers
│   ├── attendance_calculator.dart
│   ├── attendance_colors.dart
│   └── attendance_stats.dart
│
├── .nowa/                           # ⚙️ Nowa Configuration
│   └── settings.json
│
└── main.dart                        # 🚀 App Entry Point
```

---

## 📊 **Folder Organization:**

### **1. stores/** - State Management
**Purpose:** All MobX stores for global state management

**Files:**
- `attendance_store.dart` - Courses, stats, attendance data
- `auth_store.dart` - Authentication & user data
- `timetable_store.dart` - Timetable & active class
- `responsive_store.dart` - Screen dimensions & responsive sizing
- `subject_detail_store.dart` - Subject detail page state
- `mark_attendance_store.dart` - Mark attendance form state
- `course_detail_store.dart` - Course detail calendar state

**Import Example:**
```dart
import 'package:student_attendance_system/stores/attendance_store.dart';
import 'package:student_attendance_system/stores/auth_store.dart';
```

---

### **2. models/** - Data Models
**Purpose:** Data structures and model classes

**Files:**
- `student.dart` - Student model
- `course.dart` - Course model
- `attendance_record.dart` - Attendance record model
- `timetable_entry.dart` - Timetable entry model

**Import Example:**
```dart
import 'package:student_attendance_system/models/student.dart';
import 'package:student_attendance_system/models/course.dart';
```

---

### **3. pages/** - UI Screens
**Purpose:** All page/screen widgets

**Files:**
- `login_page.dart` - Login screen
- `dashboard_page.dart` - Main dashboard
- `home_page.dart` - Home/profile screen
- `active_class_page.dart` - Active class & mark attendance
- `timetable_page.dart` - Timetable view
- `reports_page.dart` - Reports & analytics
- And more...

**Import Example:**
```dart
import 'package:student_attendance_system/pages/dashboard_page.dart';
import 'package:student_attendance_system/pages/login_page.dart';
```

---

### **4. components/** - Reusable Components
**Purpose:** Reusable UI widgets used across multiple pages

**Files:**
- `attendance_card.dart` - Attendance display card
- `subject_card.dart` - Subject display card

**Import Example:**
```dart
import 'package:student_attendance_system/components/attendance_card.dart';
```

---

### **5. services/** - Business Logic Services
**Purpose:** Services for database, PDF generation, etc.

**Files:**
- `database_service.dart` - SQLite database operations
- `pdf_service.dart` - PDF generation for reports
- `auto_absent_service.dart` - Automatic absent marking

**Import Example:**
```dart
import 'package:student_attendance_system/services/database_service.dart';
import 'package:student_attendance_system/services/pdf_service.dart';
```

---

### **6. utils/** - Utilities & Helpers
**Purpose:** Helper classes, constants, calculations

**Files:**
- `attendance_calculator.dart` - Attendance calculations
- `attendance_colors.dart` - Color constants
- `attendance_stats.dart` - Statistics model

**Import Example:**
```dart
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/utils/attendance_calculator.dart';
```

---

## 🔄 **Import Path Changes:**

### **Before (Old Structure):**
```dart
import 'package:student_attendance_system/globals/attendance_store.dart';
import 'package:student_attendance_system/globals/auth_store.dart';
import 'package:student_attendance_system/attendance_colors.dart';
import 'package:student_attendance_system/database_service.dart';
```

### **After (New Structure):**
```dart
import 'package:student_attendance_system/stores/attendance_store.dart';
import 'package:student_attendance_system/stores/auth_store.dart';
import 'package:student_attendance_system/utils/attendance_colors.dart';
import 'package:student_attendance_system/services/database_service.dart';
```

---

## ✅ **Benefits:**

### **1. Better Organization:**
- ✅ Clear separation of concerns
- ✅ Easy to find files
- ✅ Logical grouping

### **2. Scalability:**
- ✅ Easy to add new stores
- ✅ Easy to add new pages
- ✅ Easy to add new services

### **3. Maintainability:**
- ✅ Clear structure
- ✅ Easy navigation
- ✅ Better for teams

### **4. Professional:**
- ✅ Industry standard structure
- ✅ Clean and organized
- ✅ Easy onboarding for new developers

---

## 📝 **Next Steps:**

1. ✅ Created folder structure
2. ✅ Moved store files to `stores/`
3. ✅ Moved utility files to `utils/`
4. ✅ Moved service files to `services/`
5. ⏳ Update import statements (in progress)
6. ⏳ Run build_runner
7. ⏳ Test application

---

## 🎯 **File Count by Folder:**

| Folder | Files | Purpose |
|--------|-------|---------|
| stores/ | 14 files | State management |
| models/ | 4 files | Data structures |
| pages/ | 13 files | UI screens |
| components/ | 2 files | Reusable widgets |
| services/ | 3 files | Business logic |
| utils/ | 3 files | Helpers & constants |

**Total:** ~39 organized files in clean structure! ✨

---

## 🎉 **Result:**

Your project now has a **clean, professional, and maintainable structure** that follows industry best practices!

```
✅ stores/     - All MobX stores in one place
✅ models/     - All data models organized
✅ pages/      - All UI screens together
✅ components/ - Reusable widgets
✅ services/   - Business logic services
✅ utils/      - Helper functions & constants
```

**Perfect for team development and long-term maintenance! 🚀**
