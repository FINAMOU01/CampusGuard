class ActivityRecord {
  final int? id;
  final String studentName;
  final String matricule;
  final double paymentPercentage;
  final DateTime timestamp;

  ActivityRecord({
    this.id,
    required this.studentName,
    required this.matricule,
    required this.paymentPercentage,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentName': studentName,
      'matricule': matricule,
      'paymentPercentage': paymentPercentage,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ActivityRecord.fromMap(Map<String, dynamic> map) {
    return ActivityRecord(
      id: map['id'],
      studentName: map['studentName'],
      matricule: map['matricule'] ?? map['matriculeId'] ?? '', // Backward compatibility
      paymentPercentage: (map['paymentPercentage'] as num?)?.toDouble() ?? 0.0,
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  String get timeFormatted {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${timestamp.day}/${timestamp.month}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  String get timeDetailed {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')} ${timestamp.hour >= 12 ? 'PM' : 'AM'}';
  }
}