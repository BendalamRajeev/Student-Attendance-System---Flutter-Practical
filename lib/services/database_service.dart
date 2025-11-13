import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:student_attendance_system/models/student.dart';
import 'package:student_attendance_system/models/course.dart';
import 'package:student_attendance_system/models/attendance_record.dart';
import 'package:student_attendance_system/models/timetable_entry.dart';

@NowaGenerated()
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('attendance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // Add phone column to students table
      try {
        await db.execute('ALTER TABLE students ADD COLUMN phone TEXT');
      } catch (e) {
        print('Error adding phone column: $e');
      }
    }
    
    if (oldVersion < 2) {
      // Add timetable table
      await db.execute('''
        CREATE TABLE timetable (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          day TEXT NOT NULL,
          start_time TEXT NOT NULL,
          end_time TEXT NOT NULL,
          subject_name TEXT NOT NULL,
          class_type TEXT
        )
      ''');

      // Recreate attendance_records with timetable_entry_id
      await db.execute('DROP TABLE IF EXISTS attendance_records');
      await db.execute('''
        CREATE TABLE attendance_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          student_id INTEGER NOT NULL,
          course_id INTEGER NOT NULL,
          timetable_entry_id INTEGER NOT NULL,
          date TEXT NOT NULL,
          status TEXT NOT NULL,
          marked_at TEXT,
          FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
          FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE,
          FOREIGN KEY (timetable_entry_id) REFERENCES timetable (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE INDEX idx_attendance_student ON attendance_records(student_id)
      ''');
      
      await db.execute('''
        CREATE INDEX idx_attendance_course ON attendance_records(course_id)
      ''');
      
      await db.execute('''
        CREATE INDEX idx_attendance_date ON attendance_records(date)
      ''');

      await db.execute('''
        CREATE INDEX idx_attendance_timetable ON attendance_records(timetable_entry_id)
      ''');

      // Insert timetable data
      await _insertTimetableData(db);
    }
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    // Students table
    await db.execute('''
      CREATE TABLE students (
        id $idType,
        name $textType,
        email $textType,
        studentId $textType UNIQUE,
        password $textType,
        semester $intType,
        department $textType,
        phone TEXT
      )
    ''');

    // Courses table
    await db.execute('''
      CREATE TABLE courses (
        id $idType,
        courseCode $textType UNIQUE,
        courseName $textType,
        instructor $textType,
        creditHours $intType,
        totalClasses $intType
      )
    ''');

    // Timetable table
    await db.execute('''
      CREATE TABLE timetable (
        id $idType,
        day $textType,
        start_time $textType,
        end_time $textType,
        subject_name $textType,
        class_type TEXT
      )
    ''');

    // Attendance records table
    await db.execute('''
      CREATE TABLE attendance_records (
        id $idType,
        student_id $intType,
        course_id $intType,
        timetable_entry_id $intType,
        date $textType,
        status $textType,
        marked_at TEXT,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE,
        FOREIGN KEY (timetable_entry_id) REFERENCES timetable (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better query performance
    await db.execute('''
      CREATE INDEX idx_attendance_student ON attendance_records(student_id)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_attendance_course ON attendance_records(course_id)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_attendance_date ON attendance_records(date)
    ''');

    await db.execute('''
      CREATE INDEX idx_attendance_timetable ON attendance_records(timetable_entry_id)
    ''');

    // Insert timetable data
    await _insertTimetableData(db);
  }

  Future<void> _insertTimetableData(Database db) async {
    final timetableData = [
      {"day": "Monday", "startTime": "9:00AM", "endTime": "12:10PM", "subjectName": "UI/UX", "classType": "PR"},
      {"day": "Monday", "startTime": "1:20PM", "endTime": "2:20PM", "subjectName": "Mentor", "classType": null},
      {"day": "Monday", "startTime": "2:20PM", "endTime": "4:20PM", "subjectName": "SET", "classType": "PR_C"},
      {"day": "Tuesday", "startTime": "9:00AM", "endTime": "12:10PM", "subjectName": "Flutter", "classType": "PR"},
      {"day": "Tuesday", "startTime": "1:20PM", "endTime": "3:20PM", "subjectName": "Flutter", "classType": "PR"},
      {"day": "Wednesday", "startTime": "9:00AM", "endTime": "12:10PM", "subjectName": "UI/UX", "classType": "PR"},
      {"day": "Wednesday", "startTime": "1:20PM", "endTime": "2:20PM", "subjectName": "UI/UX", "classType": "TUT"},
      {"day": "Wednesday", "startTime": "2:20PM", "endTime": "4:20PM", "subjectName": "DT", "classType": "C"},
      {"day": "Thursday", "startTime": "9:00AM", "endTime": "11:00AM", "subjectName": "DYMOLA", "classType": "C"},
      {"day": "Thursday", "startTime": "11:00AM", "endTime": "12:10PM", "subjectName": "SET", "classType": "TUT_C"},
      {"day": "Thursday", "startTime": "1:20PM", "endTime": "4:20PM", "subjectName": "T&P (3168-CC) / Aptitude", "classType": null},
      {"day": "Friday", "startTime": "9:00AM", "endTime": "12:10PM", "subjectName": "Flutter", "classType": "PR"},
      {"day": "Friday", "startTime": "1:20PM", "endTime": "4:20PM", "subjectName": "T&P (3168-CC) / Softskills", "classType": null},
      {"day": "Saturday", "startTime": "9:00AM", "endTime": "11:00AM", "subjectName": "Flutter", "classType": "TUT"},
      {"day": "Saturday", "startTime": "1:20PM", "endTime": "3:20PM", "subjectName": "SET", "classType": "PR_C"},
    ];

    for (final entry in timetableData) {
      final timetableEntry = TimetableEntry.fromJson(entry);
      await db.insert('timetable', timetableEntry.toMap());
    }
  }

  // Student CRUD operations
  Future<int> createStudent(Student student) async {
    final db = await database;
    return await db.insert('students', student.toJson());
  }

  Future<Student?> getStudent(int id) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Student.fromJson(maps.first);
    }
    return null;
  }

  Future<Student?> getStudentByStudentId(String studentId) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'studentId = ?',
      whereArgs: [studentId],
    );

    if (maps.isNotEmpty) {
      return Student.fromJson(maps.first);
    }
    return null;
  }

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final result = await db.query('students');
    return result.map((json) => Student.fromJson(json)).toList();
  }

  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      'students',
      student.toJson(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Course CRUD operations
  Future<int> createCourse(Course course) async {
    final db = await database;
    return await db.insert('courses', course.toJson());
  }

  Future<Course?> getCourse(int id) async {
    final db = await database;
    final maps = await db.query(
      'courses',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Course.fromJson(maps.first);
    }
    return null;
  }

  Future<List<Course>> getAllCourses() async {
    final db = await database;
    final result = await db.query('courses');
    return result.map((json) => Course.fromJson(json)).toList();
  }

  Future<int> updateCourse(Course course) async {
    final db = await database;
    return await db.update(
      'courses',
      course.toJson(),
      where: 'id = ?',
      whereArgs: [course.id],
    );
  }

  Future<int> deleteCourse(int id) async {
    final db = await database;
    return await db.delete(
      'courses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Attendance Record CRUD operations
  Future<int> createAttendanceRecord(AttendanceRecord record) async {
    final db = await database;
    return await db.insert('attendance_records', record.toJson());
  }

  Future<AttendanceRecord?> getAttendanceRecord(int id) async {
    final db = await database;
    final maps = await db.query(
      'attendance_records',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return AttendanceRecord.fromJson(maps.first);
    }
    return null;
  }

  Future<List<AttendanceRecord>> getAttendanceByStudent(int studentId) async {
    final db = await database;
    final result = await db.query(
      'attendance_records',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC',
    );
    return result.map((json) => AttendanceRecord.fromJson(json)).toList();
  }

  Future<List<AttendanceRecord>> getAttendanceByCourse(int courseId) async {
    final db = await database;
    final result = await db.query(
      'attendance_records',
      where: 'courseId = ?',
      whereArgs: [courseId],
      orderBy: 'date DESC',
    );
    return result.map((json) => AttendanceRecord.fromJson(json)).toList();
  }

  Future<List<AttendanceRecord>> getAttendanceByStudentAndCourse(
    int studentId,
    int courseId,
  ) async {
    final db = await database;
    final result = await db.query(
      'attendance_records',
      where: 'studentId = ? AND courseId = ?',
      whereArgs: [studentId, courseId],
      orderBy: 'date DESC',
    );
    return result.map((json) => AttendanceRecord.fromJson(json)).toList();
  }

  Future<AttendanceRecord?> getAttendanceByDate(
    int studentId,
    int courseId,
    DateTime date,
  ) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];
    final result = await db.query(
      'attendance_records',
      where: 'studentId = ? AND courseId = ? AND date LIKE ?',
      whereArgs: [studentId, courseId, '$dateStr%'],
    );

    if (result.isNotEmpty) {
      return AttendanceRecord.fromJson(result.first);
    }
    return null;
  }

  Future<int> updateAttendanceRecord(AttendanceRecord record) async {
    final db = await database;
    return await db.update(
      'attendance_records',
      record.toJson(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteAttendanceRecord(int id) async {
    final db = await database;
    return await db.delete(
      'attendance_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Bulk operations
  Future<void> insertSampleData() async {
    final db = await database;

    // Insert sample students
    await db.insert('students', {
      'id': 1,
      'name': 'Ahmed Ibrahim',
      'email': 'ahmed.ibrahim@university.edu',
      'studentId': 'STU001',
      'password': 'password123',
      'semester': 6,
      'department': 'Computer Science',
    });

    await db.insert('students', {
      'id': 2,
      'name': 'Fatima Khan',
      'email': 'fatima.khan@university.edu',
      'studentId': 'STU002',
      'password': 'password123',
      'semester': 5,
      'department': 'Computer Science',
    });

    await db.insert('students', {
      'id': 3,
      'name': 'Hassan Ali',
      'email': 'hassan.ali@university.edu',
      'studentId': 'STU003',
      'password': 'password123',
      'semester': 6,
      'department': 'Information Technology',
    });

    // Courses will be dynamically created from timetable subjects
    // No mock course data needed
  }

  // Timetable CRUD operations
  Future<List<TimetableEntry>> getAllTimetableEntries() async {
    final db = await database;
    final result = await db.query('timetable', orderBy: 'id ASC');
    return result.map((json) => TimetableEntry.fromMap(json)).toList();
  }

  Future<List<TimetableEntry>> getTimetableForDay(String day) async {
    final db = await database;
    final result = await db.query(
      'timetable',
      where: 'day = ?',
      whereArgs: [day],
      orderBy: 'start_time ASC',
    );
    return result.map((json) => TimetableEntry.fromMap(json)).toList();
  }

  Future<TimetableEntry?> getTimetableEntry(int id) async {
    final db = await database;
    final result = await db.query(
      'timetable',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return TimetableEntry.fromMap(result.first);
    }
    return null;
  }

  Future<List<TimetableEntry>> getTimetableForSubject(String subjectName) async {
    final db = await database;
    final result = await db.query(
      'timetable',
      where: 'subject_name = ?',
      whereArgs: [subjectName],
      orderBy: 'id ASC',
    );
    return result.map((json) => TimetableEntry.fromMap(json)).toList();
  }

  Future<List<String>> getAllSubjects() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT subject_name FROM timetable ORDER BY subject_name ASC'
    );
    return result.map((row) => row['subject_name'] as String).toList();
  }

  // New attendance operations for timetable-based system
  Future<int> markAttendanceForClass({
    required int studentId,
    required int courseId,
    required int timetableEntryId,
    required DateTime date,
    required String status,
  }) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];
    
    // Check if record already exists
    final existing = await db.query(
      'attendance_records',
      where: 'student_id = ? AND timetable_entry_id = ? AND date = ?',
      whereArgs: [studentId, timetableEntryId, dateStr],
    );

    final data = {
      'student_id': studentId,
      'course_id': courseId,
      'timetable_entry_id': timetableEntryId,
      'date': dateStr,
      'status': status,
      'marked_at': DateTime.now().toIso8601String(),
    };

    if (existing.isNotEmpty) {
      return await db.update(
        'attendance_records',
        data,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      return await db.insert('attendance_records', data);
    }
  }

  Future<Map<String, dynamic>?> getAttendanceForClass({
    required int studentId,
    required int timetableEntryId,
    required DateTime date,
  }) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];
    
    final result = await db.query(
      'attendance_records',
      where: 'student_id = ? AND timetable_entry_id = ? AND date = ?',
      whereArgs: [studentId, timetableEntryId, dateStr],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getAttendanceForSubject({
    required int studentId,
    required String subjectName,
  }) async {
    final db = await database;
    
    final result = await db.rawQuery('''
      SELECT ar.*, t.day, t.start_time, t.end_time, t.class_type
      FROM attendance_records ar
      JOIN timetable t ON ar.timetable_entry_id = t.id
      WHERE ar.student_id = ? AND t.subject_name = ?
      ORDER BY ar.date DESC, t.start_time ASC
    ''', [studentId, subjectName]);

    return result;
  }

  Future<List<Map<String, dynamic>>> getAllAttendanceForStudent(int studentId) async {
    final db = await database;
    
    final result = await db.rawQuery('''
      SELECT ar.*, t.subject_name, t.day, t.start_time, t.end_time, t.class_type
      FROM attendance_records ar
      JOIN timetable t ON ar.timetable_entry_id = t.id
      WHERE ar.student_id = ?
      ORDER BY ar.date DESC, t.start_time ASC
    ''', [studentId]);

    return result;
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('attendance_records');
    await db.delete('courses');
    await db.delete('students');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
