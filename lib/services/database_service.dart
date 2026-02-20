import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/student.dart';
import '../models/settings.dart';
import '../models/activity_record.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'campusguard.db');

    return await openDatabase(
      path,
      version: 6,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Students table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        matricule TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        program TEXT NOT NULL,
        semester TEXT NOT NULL,
        amountPaid REAL NOT NULL DEFAULT 0.0
      )
    ''');

    // Settings table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS settings(
        id INTEGER PRIMARY KEY CHECK (id = 1),
        requiredAmountPaid REAL NOT NULL DEFAULT 365000.0,
        lastSyncTime TEXT NOT NULL,
        totalRecords INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Activity records table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentName TEXT NOT NULL,
        matricule TEXT NOT NULL,
        paymentPercentage REAL NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    // Insert default settings
    await db.insert('settings', {
      'id': 1,
      'requiredAmountPaid': 365000.0,
      'lastSyncTime': DateTime.now().toIso8601String(),
      'totalRecords': 0,
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Drop old table and recreate with new schema
      await db.execute('DROP TABLE IF EXISTS students');
      await _onCreate(db, newVersion);
    }
    if (oldVersion < 3) {
      // Update students table: rename matriculeId to matricule, add program, remove level, campusStatus
      await db.execute('ALTER TABLE students RENAME COLUMN matriculeId TO matricule');
      await db.execute('ALTER TABLE students ADD COLUMN program TEXT DEFAULT ""');
      await db.execute('ALTER TABLE students DROP COLUMN level');
      await db.execute('ALTER TABLE students DROP COLUMN campusStatus');

      // Update activity_records table: replace wasAuthorized with paymentPercentage
      await db.execute('ALTER TABLE activity_records ADD COLUMN paymentPercentage REAL DEFAULT 0.0');
      await db.execute('UPDATE activity_records SET paymentPercentage = CASE WHEN wasAuthorized = 1 THEN 100.0 ELSE 0.0 END');
      await db.execute('ALTER TABLE activity_records DROP COLUMN wasAuthorized');
    }
    if (oldVersion < 4) {
      // Update settings table: add requiredAmountPaid (old columns are ignored in code)
      final result = await db.rawQuery("PRAGMA table_info(settings)");
      final columns = result.map((row) => row['name'] as String).toList();
      if (!columns.contains('requiredAmountPaid')) {
        await db.execute('ALTER TABLE settings ADD COLUMN requiredAmountPaid REAL DEFAULT 365000.0');
      }
    }
    if (oldVersion < 5) {
      // Recreate settings table with new schema (remove old payment fields)
      await db.execute('DROP TABLE IF EXISTS settings');
      await db.execute('''
        CREATE TABLE settings(
          id INTEGER PRIMARY KEY CHECK (id = 1),
          requiredAmountPaid REAL NOT NULL DEFAULT 365000.0,
          lastSyncTime TEXT NOT NULL,
          totalRecords INTEGER NOT NULL DEFAULT 0
        )
      ''');
      // Insert default settings
      await db.insert('settings', {
        'id': 1,
        'requiredAmountPaid': 365000.0,
        'lastSyncTime': DateTime.now().toIso8601String(),
        'totalRecords': 0,
      });

      // Rename matriculeId to matricule in activity_records if exists
      final columns = await db.rawQuery("PRAGMA table_info(activity_records)");
      final columnNames = columns.map((row) => row['name'] as String).toList();
      if (columnNames.contains('matriculeId')) {
        await db.execute('ALTER TABLE activity_records RENAME COLUMN matriculeId TO matricule');
      }
    }
    if (oldVersion < 6) {
      // Ensure settings table has correct schema
      await db.execute('DROP TABLE IF EXISTS settings');
      await db.execute('''
        CREATE TABLE settings(
          id INTEGER PRIMARY KEY CHECK (id = 1),
          requiredAmountPaid REAL NOT NULL DEFAULT 365000.0,
          lastSyncTime TEXT NOT NULL,
          totalRecords INTEGER NOT NULL DEFAULT 0
        )
      ''');
      // Insert default settings
      await db.insert('settings', {
        'id': 1,
        'requiredAmountPaid': 365000.0,
        'lastSyncTime': DateTime.now().toIso8601String(),
        'totalRecords': 0,
      });
    }
  }

  // Student operations
  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert('students', student.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('students');
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  Future<Student?> getStudentByMatricule(String matricule) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'matricule = ?',
      whereArgs: [matricule],
    );
    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Student>> searchStudents(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'name LIKE ? OR matricule LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      'students',
      student.toMap(),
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

  Future<int> getStudentCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM students');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> clearAllStudents() async {
    final db = await database;
    await db.delete('students');
  }

  // Settings operations
  Future<AppSettings> getSettings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('settings');
    if (maps.isNotEmpty) {
      return AppSettings.fromMap(maps.first);
    }
    return AppSettings.defaultSettings;
  }

  Future<int> updateSettings(AppSettings settings) async {
    final db = await database;
    return await db.update(
      'settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // Activity records operations
  Future<int> insertActivityRecord(ActivityRecord record) async {
    final db = await database;
    return await db.insert('activity_records', record.toMap());
  }

  Future<List<ActivityRecord>> getRecentActivities({int limit = 10}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'activity_records',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return List.generate(maps.length, (i) => ActivityRecord.fromMap(maps[i]));
  }

  Future<int> deleteActivityRecord(int id) async {
    final db = await database;
    return await db.delete(
      'activity_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearAllActivities() async {
    final db = await database;
    await db.delete('activity_records');
  }

  Future<int> getActivityCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM activity_records');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Bulk operations for CSV import
  Future<void> batchInsertStudents(List<Student> students) async {
    final db = await database;
    final batch = db.batch();

    for (final student in students) {
      batch.insert('students', student.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}