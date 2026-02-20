class AppSettings {
  final double requiredAmountPaid;
  final String lastSyncTime;
  final int totalRecords;

  AppSettings({
    required this.requiredAmountPaid,
    required this.lastSyncTime,
    required this.totalRecords,
  });

  Map<String, dynamic> toMap() {
    return {
      'requiredAmountPaid': requiredAmountPaid,
      'lastSyncTime': lastSyncTime,
      'totalRecords': totalRecords,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      requiredAmountPaid: (map['requiredAmountPaid'] as num?)?.toDouble() ?? 365000.0,
      lastSyncTime: map['lastSyncTime'] ?? DateTime.now().toIso8601String(),
      totalRecords: map['totalRecords'] ?? 0,
    );
  }

  AppSettings copyWith({
    double? requiredAmountPaid,
    String? lastSyncTime,
    int? totalRecords,
  }) {
    return AppSettings(
      requiredAmountPaid: requiredAmountPaid ?? this.requiredAmountPaid,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      totalRecords: totalRecords ?? this.totalRecords,
    );
  }

  static AppSettings get defaultSettings => AppSettings(
    requiredAmountPaid: 365000.0,
    lastSyncTime: DateTime.now().toIso8601String(),
    totalRecords: 0,
  );
}