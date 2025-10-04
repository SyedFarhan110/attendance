class Person {
  final String id;
  final String name;
  final String rollNumber; // For students, employee ID for teachers
  String attendanceStatus;

  Person({
    required this.id,
    required this.name,
    required this.rollNumber,
    this.attendanceStatus = 'present',
  });

  factory Person.fromMap(Map<String, dynamic> map) {
    return Person(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      rollNumber: map['rollNumber']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rollNumber': rollNumber,
      'attendanceStatus': attendanceStatus,
    };
  }
}