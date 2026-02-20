import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/student.dart';
import 'home_screen.dart';
import 'student_search_screen.dart';
import 'settings_screen.dart';

class CsvImportScreen extends StatefulWidget {
  const CsvImportScreen({super.key});

  @override
  State<CsvImportScreen> createState() => _CsvImportScreenState();
}

class _CsvImportScreenState extends State<CsvImportScreen> {
  bool _isImporting = false;

  Future<void> _parseCsv() async {
    setState(() => _isImporting = true);
    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final result = await provider.parseCsv();
      if (mounted) {
        if (result.isSuccess) {
          _showPreviewDialog(result.students, result.errors);
        } else {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Parse Failed'),
              content: Text(result.errorMessage!),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Parse Failed'),
            content: Text('An error occurred: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  void _showPreviewDialog(List<Student> students, List<String> errors) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(errors.isEmpty ? 'Preview Import Data' : 'Preview Import Data (Errors Found)'),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          height: 400,
          child: Column(
            children: [
              if (errors.isNotEmpty) ...[
                Text('Errors (${errors.length}):', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Expanded(
                  flex: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView(
                      children: errors.map((error) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                        child: Text(
                          '• $error',
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Expanded(
                flex: errors.isEmpty ? 1 : 2,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Matricule ID')),
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Program')),
                      DataColumn(label: Text('Semester')),
                      DataColumn(label: Text('Amount Paid')),
                    ],
                    rows: students.take(10).map((student) => DataRow(
                      cells: [
                        DataCell(Text(student.matricule)),
                        DataCell(Text(student.name)),
                        DataCell(Text(student.program)),
                        DataCell(Text(student.semester)),
                        DataCell(Text('${student.amountPaid.toStringAsFixed(0)} FCFA')),
                      ],
                    )).toList(),
                  ),
                ),
              ),
              if (students.length > 10) Text('Showing first 10 of ${students.length} records'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: errors.isEmpty ? () async {
              Navigator.of(context).pop();
              await _importStudents(students);
            } : null,
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  Future<void> _importStudents(List<Student> students) async {
    setState(() => _isImporting = true);
    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final result = await provider.importParsedStudents(students);
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(result.isSuccess ? 'Import Successful' : 'Import Failed'),
            content: Text(result.summary),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Import Failed'),
            content: Text('An error occurred: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
    finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[900]
            : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Update Database',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Show help dialog
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Help'),
                  content: const Text('This screen allows you to import CSV files to update the student database. Ensure the file follows the V2 schema.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            child: const Text(
              'Help',
              style: TextStyle(
                color: Color(0xFF137FEC),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Section
            const SizedBox(height: 16),
            const Text(
              'Import New Records',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Select a .csv file to update the local student verification database. Ensure the file follows the V2 schema.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Current Status Card
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF192633)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  const BoxShadow(
                    color: Color.fromRGBO(128, 128, 128, 0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header with gradient
                  Container(
                    height: 96,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF137FEC),
                          Color(0xFF0D5BA8),
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Row(
                          children: [
                            Icon(
                              Icons.dns,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Local Database Status',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Total Records',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[500],
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  provider.settings.totalRecords.toString(),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'System Ready',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            Flexible(
                              child: Builder(
                                builder: (context) {
                                  const List<String> monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                                  DateTime lastUpdated = DateTime.parse(provider.settings.lastSyncTime);
                                  String formattedDate = '${monthNames[lastUpdated.month - 1]} ${lastUpdated.day.toString().padLeft(2, '0')}, ${lastUpdated.year}';
                                  return Text(
                                    'Last Updated: $formattedDate',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500],
                                    ),
                                    textAlign: TextAlign.right,
                                    softWrap: true,
                                    maxLines: 2,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Main Action Buttons
            ElevatedButton(
              onPressed: _isImporting ? null : _parseCsv,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF137FEC),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isImporting)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  else
                    const Icon(Icons.upload_file, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    _isImporting ? 'Importing...' : 'Select CSV File',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final result = await provider.checkIntegrity();
                      if (mounted) {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(result.isValid ? 'Integrity Check Passed' : 'Integrity Issues Found'),
                            content: Text(result.message),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey[300]!),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.security, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Check Integrity',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Recent Activity Logs'),
                          content: SizedBox(
                            width: double.maxFinite,
                            height: 300,
                            child: provider.recentActivities.isEmpty
                                ? const Center(child: Text('No recent activities'))
                                : ListView(
                                    children: provider.recentActivities.map((activity) {
                                      final date = '${activity.timestamp.month.toString().padLeft(2, '0')}/${activity.timestamp.day.toString().padLeft(2, '0')}';
                                      int hour12 = activity.timestamp.hour % 12;
                                      if (hour12 == 0) hour12 = 12;
                                      String period = activity.timestamp.hour >= 12 ? 'PM' : 'AM';
                                      final time = '${hour12}:${activity.timestamp.minute.toString().padLeft(2, '0')} $period';
                                      return ListTile(
                                        leading: Icon(
                                          activity.studentName == 'CSV Import' ? Icons.download_done : (activity.paymentPercentage > 0 ? Icons.check_circle : Icons.error),
                                          color: activity.studentName == 'CSV Import' ? Colors.blue : (activity.paymentPercentage > 0 ? Colors.green : Colors.red),
                                        ),
                                        title: Text(activity.studentName == 'CSV Import' ? 'Import Successful' : (activity.paymentPercentage > 0 ? 'Verification Successful' : 'Verification Failed')),
                                        subtitle: Text(activity.studentName == 'CSV Import' ? 'Records added to database' : '${activity.studentName} - ${activity.matricule}'),
                                        trailing: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(date, style: const TextStyle(fontSize: 12)),
                                            Text(time, style: const TextStyle(fontSize: 12)),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey[300]!),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'View Logs',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Recent Activity
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Consumer<AppProvider>(
              builder: (context, innerProvider, child) {
                final activities = innerProvider.recentActivities.take(2); // Show last 2
                if (activities.isEmpty) {
                  return const Text(
                    'No recent activity',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  );
                }
                return Column(
                  children: activities.map((activity) {
                    final date = '${activity.timestamp.month.toString().padLeft(2, '0')}/${activity.timestamp.day.toString().padLeft(2, '0')}';
                    int hour12 = activity.timestamp.hour % 12;
                    if (hour12 == 0) hour12 = 12;
                    String period = activity.timestamp.hour >= 12 ? 'PM' : 'AM';
                    final time = '${hour12}:${activity.timestamp.minute.toString().padLeft(2, '0')} $period';
                    return Column(
                      children: [
                        _buildActivityItem(
                          icon: activity.studentName == 'CSV Import' ? Icons.download_done : (activity.paymentPercentage > 0 ? Icons.check_circle : Icons.error),
                          iconColor: activity.studentName == 'CSV Import' ? Colors.blue : (activity.paymentPercentage > 0 ? Colors.green : Colors.red),
                          title: activity.studentName == 'CSV Import' ? 'Import Successful' : (activity.paymentPercentage > 0 ? 'Verification Successful' : 'Verification Failed'),
                          subtitle: activity.studentName == 'CSV Import' ? 'Records added to database' : '${activity.studentName} - ${activity.matricule}',
                          date: date,
                          time: time,
                          context: context,
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 32), // For bottom spacing
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF151e29)
              : Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.grey[300]!,
              width: 1,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              icon: Icons.home,
              label: 'Home',
              isActive: false,
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              ),
            ),
            _buildNavItem(
              icon: Icons.person_search,
              label: 'Search',
              isActive: false,
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const StudentSearchScreen()),
              ),
            ),
            _buildNavItem(
              icon: Icons.cloud_sync,
              label: 'Database',
              isActive: true,
            ),
            _buildNavItem(
              icon: Icons.settings,
              label: 'Settings',
              isActive: false,
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
);
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isActive,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 28,
              color: isActive ? const Color(0xFF137FEC) : Colors.grey[400],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? const Color(0xFF137FEC) : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String date,
    required String time,
    required BuildContext context,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF192633)
            : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          const BoxShadow(
            color: Color.fromRGBO(128, 128, 128, 0.05),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(25),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                date,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500],
                ),
              ),
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
