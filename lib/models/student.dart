class Student {
  final int? id;
  final String matricule;
  final String name;
  final String program;
  final String semester;
  final double amountPaid;

  double get paymentPercentage => (amountPaid / 365000) * 100;

  Student({
    this.id,
    required this.matricule,
    required this.name,
    required this.program,
    required this.semester,
    required this.amountPaid,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'matricule': matricule,
      'name': name,
      'program': program,
      'semester': semester,
      'amountPaid': amountPaid,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      matricule: map['matricule'] as String,
      name: map['name'] as String,
      program: map['program'] as String,
      semester: map['semester'] as String,
      amountPaid: (map['amountPaid'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Student copyWith({
    int? id,
    String? matricule,
    String? name,
    String? program,
    String? semester,
    double? amountPaid,
  }) {
    return Student(
      id: id ?? this.id,
      matricule: matricule ?? this.matricule,
      name: name ?? this.name,
      program: program ?? this.program,
      semester: semester ?? this.semester,
      amountPaid: amountPaid ?? this.amountPaid,
    );
  }
}