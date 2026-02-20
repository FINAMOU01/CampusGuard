import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'database_service.dart';
import '../models/student.dart';

class CsvImportService {
  final DatabaseService _databaseService = DatabaseService();

  Future<CsvParseResult> parseFromFile() async {
    try {
      // Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null || result.files.isEmpty) {
        return CsvParseResult.error('No file selected');
      }

      String csvString;
      final bytes = result.files.first.bytes;
      if (bytes != null) {
        csvString = utf8.decode(bytes);
      } else if (result.files.first.path != null) {
        final file = File(result.files.first.path!);
        csvString = await file.readAsString();
      } else {
        return CsvParseResult.error('Unable to read file');
      }

      // Parse CSV
      final csvData = const CsvToListConverter().convert(csvString);

      if (csvData.isEmpty) {
        return CsvParseResult.error('CSV file is empty');
      }

      // Validate headers (assuming first row is headers)
      final headers = csvData[0].map((e) => e.toString().toLowerCase().trim()).toList();

      // Expected headers (flexible matching)
      final requiredFields = ['matricule', 'name', 'program', 'semester', 'amountpaid'];

      for (final field in requiredFields) {
        if (!headers.contains(field)) {
          return CsvParseResult.error('Missing required column: $field');
        }
      }

      // Parse students
      final students = <Student>[];
      final errors = <String>[];

      for (int i = 1; i < csvData.length; i++) {
        try {
          final row = csvData[i];
          if (row.length < headers.length) continue; // Skip incomplete rows

          final studentData = <String, dynamic>{};
          for (int j = 0; j < headers.length && j < row.length; j++) {
            studentData[headers[j]] = row[j]?.toString().trim() ?? '';
          }

          // Create student
          final amountPaid = double.tryParse(studentData['amountpaid']?.toString() ?? '0') ?? 0.0;
          final student = Student(
            matricule: studentData['matricule'] ?? '',
            name: studentData['name'] ?? '',
            program: studentData['program'] ?? '',
            semester: studentData['semester'] ?? '',
            amountPaid: amountPaid,
          );

          // Validate required fields
          if (student.matricule.isEmpty || student.name.isEmpty) {
            errors.add('Row ${i + 1}: Missing matricule or name');
            continue;
          }

          students.add(student);

        } catch (e) {
          errors.add('Row ${i + 1}: ${e.toString()}');
        }
      }

      if (students.isEmpty) {
        return CsvParseResult.error('No valid students found in CSV');
      }

      return CsvParseResult.success(
        students: students,
        errors: errors,
      );

    } catch (e) {
      return CsvParseResult.error('Parse failed: ${e.toString()}');
    }
  }

  Future<CsvImportResult> importStudents(List<Student> students) async {
    try {
      if (students.isEmpty) {
        return CsvImportResult.error('No students to import');
      }

      // Import to database
      await _databaseService.batchInsertStudents(students);

      // Update settings with new count and sync time
      final currentSettings = await _databaseService.getSettings();
      final newSettings = currentSettings.copyWith(
        totalRecords: await _databaseService.getStudentCount(),
        lastSyncTime: DateTime.now().toIso8601String(),
      );
      await _databaseService.updateSettings(newSettings);

      return CsvImportResult.success(
        successCount: students.length,
      );

    } catch (e) {
      return CsvImportResult.error('Import failed: ${e.toString()}');
    }
  }

  bool _parseBool(dynamic value) {
    if (value == null) return false;
    final str = value.toString().toLowerCase().trim();
    return str == 'true' || str == '1' || str == 'yes' || str == 'paid';
  }
}

class CsvParseResult {
  final bool isSuccess;
  final List<Student> students;
  final List<String> errors;
  final String? errorMessage;

  CsvParseResult.success({
    required this.students,
    this.errors = const [],
  }) : isSuccess = true, errorMessage = null;

  CsvParseResult.error(this.errorMessage)
      : isSuccess = false,
         students = [],
         errors = [];
}

class CsvImportResult {
  final bool isSuccess;
  final int successCount;
  final int errorCount;
  final List<String> errors;
  final String? errorMessage;

  CsvImportResult.success({
    required this.successCount,
    this.errorCount = 0,
    this.errors = const [],
  }) : isSuccess = true, errorMessage = null;

  CsvImportResult.error(this.errorMessage)
      : isSuccess = false,
         successCount = 0,
         errorCount = 0,
         errors = [];

  String get summary {
    if (!isSuccess) return errorMessage!;
    if (errorCount == 0) {
      return '$successCount records imported successfully';
    }
    return '$successCount records imported, $errorCount errors';
  }
}