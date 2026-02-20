import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/settings.dart';
import '../models/activity_record.dart';
import '../services/database_service.dart';
import '../services/csv_import_service.dart';

class AppProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final CsvImportService _csvImportService = CsvImportService();

  AppSettings _settings = AppSettings.defaultSettings;
  List<ActivityRecord> _recentActivities = [];
  bool _isLoading = false;
  String? _errorMessage;

  AppSettings get settings => _settings;
  List<ActivityRecord> get recentActivities => _recentActivities;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize provider
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _settings = await _databaseService.getSettings();
      _recentActivities = await _databaseService.getRecentActivities();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to initialize app: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Settings operations
  Future<void> updateSettings(AppSettings newSettings) async {
    try {
      await _databaseService.updateSettings(newSettings);
      _settings = newSettings;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to update settings: ${e.toString()}';
      notifyListeners();
    }
  }

  // Student operations
  Future<Student?> getStudentByMatricule(String matriculeId) async {
    try {
      return await _databaseService.getStudentByMatricule(matriculeId);
    } catch (e) {
      _errorMessage = 'Failed to find student: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  Future<List<Student>> searchStudents(String query) async {
    try {
      return await _databaseService.searchStudents(query);
    } catch (e) {
      _errorMessage = 'Search failed: ${e.toString()}';
      notifyListeners();
      return [];
    }
  }

  // Verification logic
  Future<Student?> verifyStudent(String query) async {
    try {
      Student? student;

      // First try as matricule
      student = await getStudentByMatricule(query.trim());
      if (student == null) {
        // Try search by name
        final results = await searchStudents(query.trim());
        if (results.length == 1) {
          student = results.first;
        } else if (results.isEmpty) {
          return null; // No match
        } else {
          // Multiple matches, can't decide
          _errorMessage = 'Multiple students found with that name. Please use matricule.';
          notifyListeners();
          return null;
        }
      }

      // Record activity
      final activity = ActivityRecord(
        studentName: student.name,
        matricule: student.matricule,
        paymentPercentage: student.paymentPercentage,
        timestamp: DateTime.now(),
      );

      await _databaseService.insertActivityRecord(activity);
      _recentActivities = await _databaseService.getRecentActivities();
      notifyListeners();

      return student;
    } catch (e) {
      _errorMessage = 'Verification failed: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  // CSV Import
  Future<CsvParseResult> parseCsv() async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _csvImportService.parseFromFile();
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Parse failed: ${e.toString()}';
      notifyListeners();
      return CsvParseResult.error(e.toString());
    }
  }

  Future<CsvImportResult> importParsedStudents(List<Student> students) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _csvImportService.importStudents(students);

      if (result.isSuccess) {
        // Add activity record for the import
        final importActivity = ActivityRecord(
          studentName: 'CSV Import',
          matricule: '',
          paymentPercentage: 0.0,
          timestamp: DateTime.now(),
        );
        await _databaseService.insertActivityRecord(importActivity);

        // Refresh settings and activities
        _settings = await _databaseService.getSettings();
        _recentActivities = await _databaseService.getRecentActivities();
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Import failed: ${e.toString()}';
      notifyListeners();
      return CsvImportResult.error(e.toString());
    }
  }

  // Activity operations
  Future<void> clearActivities() async {
    try {
      await _databaseService.clearAllActivities();
      _recentActivities = [];
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to clear activities: ${e.toString()}';
      notifyListeners();
    }
  }

  // Integrity check
  Future<IntegrityCheckResult> checkIntegrity() async {
    try {
      final students = await _databaseService.getAllStudents();
      final issues = <String>[];

      // Check if data exists
      if (students.isEmpty) {
        return IntegrityCheckResult(
          isValid: false,
          message: 'No student data found. Please import a CSV file first.',
        );
      }

      // Check for required fields
      for (final student in students) {
        if (student.matricule.isEmpty ||
            student.name.isEmpty ||
            student.semester.isEmpty) {
          issues.add('Student ${student.matricule} has missing required fields');
        }
      }

      // Check for duplicate matricules
      final matricules = students.map((s) => s.matricule).toSet();
      if (matricules.length != students.length) {
        final duplicates = students
            .fold<Map<String, int>>({}, (map, student) {
              map[student.matricule] = (map[student.matricule] ?? 0) + 1;
              return map;
            })
            .entries
            .where((e) => e.value > 1)
            .map((e) => e.key)
            .toList();
        if (duplicates.isNotEmpty) {
          issues.add('Duplicate matricules found: ${duplicates.join(', ')}');
        }
      }

      if (issues.isEmpty) {
        return IntegrityCheckResult(
          isValid: true,
          message: 'Database integrity check passed. All data is valid.',
        );
      } else {
        return IntegrityCheckResult(
          isValid: false,
          message: 'Integrity issues found:\n${issues.join('\n')}',
        );
      }
    } catch (e) {
      return IntegrityCheckResult(
        isValid: false,
        message: 'Failed to check integrity: ${e.toString()}',
      );
    }
  }

  // Error handling
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

class IntegrityCheckResult {
  final bool isValid;
  final String message;

  IntegrityCheckResult({
    required this.isValid,
    required this.message,
  });
}