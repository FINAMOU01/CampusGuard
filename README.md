# CampusGuard - Student Payment Verification System

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.8.0+-02569B?style=flat-square&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.8.0+-0175C2?style=flat-square&logo=dart)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-blue?style=flat-square)

</div>

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Features](#features)
3. [Architecture](#architecture)
4. [Project Structure](#project-structure)
5. [Data Models](#data-models)
6. [Services](#services)
7. [Screens](#screens)
8. [State Management](#state-management)
9. [CSV Import Format](#csv-import-format)
10. [Database Schema](#database-schema)
11. [Installation & Setup](#installation--setup)
12. [Building](#building)
13. [Usage Guide](#usage-guide)
14. [Dependencies](#dependencies)

---

## 🔍 Project Overview

**CampusGuard** is a Flutter-based mobile application designed for campus security personnel to verify student payment status at gate entries. The application allows security staff to quickly search for students by matricule (student ID) or name and verify whether they have paid the required tuition fees.

### Purpose

The primary purpose of CampusGuard is to:
- Provide quick offline access to student payment records
- Verify student identity and payment status at campus entry points
- Maintain a local database that can be updated via CSV import
- Track and log all verification activities for audit purposes

---

## ✨ Features

### Core Features

| Feature | Description |
|---------|-------------|
| **Student Search** | Search students by matricule (ID) or name |
| **Payment Verification** | Verify if student has paid the required tuition amount |
| **CSV Import** | Import student records from CSV files |
| **Activity Logging** | Track all verification activities with timestamps |
| **Database Management** | Local SQLite database for offline access |
| **Integrity Check** | Validate imported data for duplicates and missing fields |
| **Configurable Payment Threshold** | Set the required payment amount (default: 365,000 FCA) |

### User Interface Features

- **Dark/Light Theme Support** - Automatic theme based on system settings
- **Responsive Design** - Works on mobile, tablet, and desktop
- **Bottom Navigation** - Easy access to Home, Search, Database, and Settings
- **Real-time Stats** - Display last sync time and total records on home screen
- **Recent Activity** - Quick view of recent verification activities

---

## 🏗️ Architecture

The application follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models (business entities)
│   ├── student.dart
│   ├── activity_record.dart
│   └── settings.dart
├── providers/                # State management (Provider pattern)
│   └── app_provider.dart
├── screens/                  # UI screens (presentation layer)
│   ├── home_screen.dart
│   ├── student_search_screen.dart
│   ├── student_result_screen.dart
│   ├── csv_import_screen.dart
│   └── settings_screen.dart
└── services/                 # Business logic & data access
    ├── database_service.dart
    └── csv_import_service.dart
```

### Architecture Layers

| Layer | Responsibility |
|-------|----------------|
| **Presentation** | UI widgets, screens, user interaction |
| **Business Logic** | Provider state management, verification logic |
| **Data Access** | Database operations, CSV parsing |
| **Models** | Data entities and serialization |

---

## 📁 Project Structure

```
campusguard/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   ├── student.dart             # Student data model
│   │   ├── activity_record.dart     # Activity log model
│   │   └── settings.dart            # App settings model
│   ├── providers/
│   │   └── app_provider.dart         # Global state management
│   ├── screens/
│   │   ├── home_screen.dart         # Main dashboard
│   │   ├── student_search_screen.dart  # Student search/verification
│   │   ├── student_result_screen.dart   # Verification result display
│   │   ├── csv_import_screen.dart   # CSV import interface
│   │   └── settings_screen.dart     # App configuration
│   └── services/
│       ├── database_service.dart     # SQLite database operations
│       └── csv_import_service.dart   # CSV parsing & import
├── android/                          # Android platform files
├── ios/                             # iOS platform files
├── web/                             # Web platform files
├── linux/                           # Linux platform files
├── macos/                           # macOS platform files
├── windows/                         # Windows platform files
├── pubspec.yaml                     # Dependencies configuration
└── README.md                        # This file
```

---

## 📊 Data Models

### Student Model

Represents a student record in the system.

```dart
class Student {
  final int? id;              // Database ID (auto-generated)
  final String matricule;     // Unique student ID (e.g., ICTU2024001)
  final String name;          // Full name
  final String program;       // Academic program
  final String semester;      // Current semester
  final double amountPaid;    // Amount paid in FCA
}
```

**Key Methods:**
- `toMap()` - Converts to database map
- `fromMap(Map)` - Creates from database map
- `copyWith()` - Creates a copy with optional modifications
- `paymentPercentage` - Calculates payment percentage (amountPaid / 365000 * 100)

---

### ActivityRecord Model

Represents a verification activity log entry.

```dart
class ActivityRecord {
  final int? id;                    // Database ID
  final String studentName;         // Student's name
  final String matricule;            // Student's ID
  final double paymentPercentage;   // Payment percentage at verification
  final DateTime timestamp;          // Verification timestamp
}
```

**Key Methods:**
- `timeFormatted` - Returns relative time (e.g., "2h ago", "Just now")
- `timeDetailed` - Returns formatted time (e.g., "02:30 PM")

---

### AppSettings Model

Stores application configuration.

```dart
class AppSettings {
  final double requiredAmountPaid;  // Required payment amount (default: 365,000 FCA)
  final String lastSyncTime;       // Last CSV import timestamp
  final int totalRecords;          // Total student records in database
}
```

**Default Settings:**
- Required Amount: 365,000 FCA
- Last Sync Time: Current timestamp
- Total Records: 0

---

## 🔧 Services

### DatabaseService

Handles all SQLite database operations. Implements a singleton pattern for database access.

**Key Methods:**

| Method | Description |
|--------|-------------|
| `getStudentByMatricule(id)` | Retrieve student by ID |
| `searchStudents(query)` | Search by name or matricule |
| `getAllStudents()` | Get all students |
| `insertStudent(student)` | Insert/update a student |
| `batchInsertStudents(list)` | Bulk insert students |
| `getSettings()` | Get app settings |
| `updateSettings(settings)` | Update app settings |
| `insertActivityRecord(record)` | Log verification activity |
| `getRecentActivities(limit)` | Get recent activities |
| `checkIntegrity()` | Validate database integrity |

**Database Version:** 6 (with migration support)

---

### CsvImportService

Handles CSV file parsing and import operations.

**Key Methods:**

| Method | Description |
|--------|-------------|
| `parseFromFile()` | Pick and parse a CSV file |
| `importStudents(students)` | Import parsed students to database |

**CSV Parse Result Types:**
- `CsvParseResult.success(students, errors)` - Successful parse with optional errors
- `CsvParseResult.error(message)` - Parse failure

---

## 📱 Screens

### HomeScreen

The main dashboard showing:
- Last sync time and date
- Total student records count
- Quick access to student verification
- Quick access to CSV import
- Recent activity list

**Navigation:** Bottom nav with 4 tabs

---

### StudentSearchScreen

Student verification interface with:
- Large search input field
- Search by matricule or name
- Verify button
- Recent activity display
- Clear history option

---

### StudentResultScreen

Displays verification results:
- Student profile avatar
- Student name and matricule
- Semester information
- Amount paid
- Payment percentage
- Visual status indicator (Paid/Unpaid)
- Next Student and Return Home buttons

---

### CsvImportScreen

CSV import interface with:
- Current database status display
- Select CSV file button
- Import preview with validation
- Error reporting
- Integrity check functionality

**Actions:**
- Import CSV - Opens file picker for CSV selection
- Check Integrity - Validates database for issues

---

### SettingsScreen

Application configuration with:
- Required payment amount input
- Database status display
- Last sync time
- Quick access to CSV import
- Enforcement banner

---

## 🧠 State Management

The application uses **Provider** pattern for state management:

### AppProvider

Central state management class providing:

```dart
class AppProvider with ChangeNotifier {
  // State
  AppSettings settings;
  List<ActivityRecord> recentActivities;
  bool isLoading;
  String? errorMessage;

  // Methods
  Future<void> initialize();
  Future<void> updateSettings(AppSettings);
  Future<Student?> getStudentByMatricule(String);
  Future<List<Student>> searchStudents(String);
  Future<Student?> verifyStudent(String);
  Future<CsvParseResult> parseCsv();
  Future<CsvImportResult> importParsedStudents(List<Student>);
  Future<void> clearActivities();
  Future<IntegrityCheckResult> checkIntegrity();
}
```

**Initialization:**
```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AppProvider()..initialize()),
  ],
  child: MaterialApp(...)
)
```

---

## 📄 CSV Import Format

### Required CSV Schema (V2)

The CSV file must contain the following columns:

| Column | Type | Description | Example |
|--------|------|-------------|---------|
| matricule | String | Unique student ID | ICTU2024001 |
| name | String | Full name | John Doe |
| program | String | Academic program | Computer Science |
| semester | String | Current semester | Semester 1 |
| amountpaid | Number | Amount paid in FCA | 365000 |

### Example CSV

```csv
matricule,name,program,semester,amountpaid
ICTU2024001,John Doe,Computer Science,Semester 1,365000
ICTU2024002,Jane Smith,Business Admin,Semester 2,200000
ICTU2024003,Bob Johnson,Engineering,Semester 1,365000
```

### Import Process

1. User clicks "Select CSV File"
2. System opens file picker (CSV files only)
3. System validates CSV structure
4. Preview dialog shows first 10 records
5. User confirms import
6. Records are batch inserted to database
7. Settings are updated (totalRecords, lastSyncTime)

---

## 🗄️ Database Schema

### Tables

#### students

| Column | Type | Constraints |
|--------|------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| matricule | TEXT | UNIQUE NOT NULL |
| name | TEXT | NOT NULL |
| program | TEXT | NOT NULL |
| semester | TEXT | NOT NULL |
| amountPaid | REAL | NOT NULL DEFAULT 0.0 |

#### settings

| Column | Type | Constraints |
|--------|------|-------------|
| id | INTEGER | PRIMARY KEY CHECK (id = 1) |
| requiredAmountPaid | REAL | NOT NULL DEFAULT 365000.0 |
| lastSyncTime | TEXT | NOT NULL |
| totalRecords | INTEGER | NOT NULL DEFAULT 0 |

#### activity_records

| Column | Type | Constraints |
|--------|------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| studentName | TEXT | NOT NULL |
| matricule | TEXT | NOT NULL |
| paymentPercentage | REAL | NOT NULL |
| timestamp | TEXT | NOT NULL |

---

## 💻 Installation & Setup

### Prerequisites

- Flutter SDK 3.8.0 or higher
- Dart SDK 3.8.0 or higher
- Android SDK (for Android builds)
- Xcode (for iOS builds)
- IDE (VS Code or Android Studio recommended)

### Steps

1. **Clone the repository**
   ```bash
   cd campusguard
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### Android
- Open `android/app/build.gradle.kts` to configure app name, version, and signing
- Minimum SDK: 21 (Android 5.0)
- Target SDK: 34 (Android 14)

#### iOS
- Open `ios/Runner/Info.plist` to configure app permissions
- Requires iOS 12.0 or higher

---

## 🔨 Building

### Debug Build

```bash
flutter build apk --debug
```

### Release Build

```bash
flutter build apk --release
```

### Web Build

```bash
flutter build web
```

### Platform-Specific Builds

```bash
# iOS
flutter build ios --release

# Linux
flutter build linux --release

# macOS
flutter build macos --release

# Windows
flutter build windows --release
```

---

## 📖 Usage Guide

### Initial Setup

1. **Launch the app** - The home screen will display with zero records
2. **Import student data** - Navigate to Database tab and click "Select CSV File"
3. **Verify CSV format** - Ensure your CSV follows the V2 schema
4. **Complete import** - Review preview and confirm import
5. **Configure settings** - Optionally adjust the required payment amount

### Daily Usage

1. **Open app** - Home screen shows last sync time and record count
2. **Verify student** - Tap "Verify Student" or navigate to Search tab
3. **Enter search query** - Enter matricule (e.g., ICTU2024001) or student name
4. **View result** - See payment status, amount paid, and percentage
5. **Allow/Deny entry** - Based on payment verification

### Managing Data

- **Update records** - Import new CSV file (will merge/replace)
- **Check integrity** - Verify data for duplicates or missing fields
- **Clear history** - Remove activity logs from Search screen

---

## 📦 Dependencies

### Core Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| flutter | SDK | UI framework |
| cupertino_icons | ^1.0.8 | iOS-style icons |

### Database & Storage

| Package | Version | Purpose |
|---------|---------|---------|
| sqflite | ^2.3.3 | SQLite database |
| path_provider | ^2.1.3 | File system paths |

### Data Processing

| Package | Version | Purpose |
|---------|---------|---------|
| csv | ^6.0.0 | CSV parsing |
| file_picker | ^8.0.5 | File selection |

### State Management

| Package | Version | Purpose |
|---------|---------|---------|
| provider | ^6.1.2 | State management |

### Platform Features

| Package | Version | Purpose |
|---------|---------|---------|
| mobile_scanner | ^5.1.1 | Barcode/QR scanning |

---

## 📱 Version Information

- **App Version:** 1.0.0+1
- **Flutter SDK:** ^3.8.0
- **Database Version:** 6
- **Build:** Debug/Release

---

## 🔐 Security & Permissions

### Android Permissions

- `INTERNET` - For potential future API integration
- `READ_EXTERNAL_STORAGE` - For CSV file access
- `CAMERA` - For barcode scanning (optional feature)

### Data Privacy

- All data is stored locally on the device
- No data is sent to external servers
- CSV files are processed locally

---

## 🛠️ Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| Empty search results | Ensure CSV is imported correctly |
| CSV import fails | Verify CSV format matches V2 schema |
| Database errors | Try clearing app data and re-importing |
| Build errors | Run `flutter clean` and rebuild |

### Debug Commands

```bash
# Clean build cache
flutter clean

# Get packages
flutter pub get

# Run with verbose output
flutter run -v

# Analyze code
flutter analyze
```

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 👤 Author

Developed for campus security management at higher education institutions.

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Provider package for state management
- sqflite for local database support
