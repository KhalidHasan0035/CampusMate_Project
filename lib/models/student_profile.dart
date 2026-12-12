class StudentProfile {
  final String name;
  final String studentId;
  final String department;
  final String semester;
  final String email;

  const StudentProfile({
    required this.name,
    required this.studentId,
    required this.department,
    required this.semester,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'studentId': studentId,
        'department': department,
        'semester': semester,
        'email': email,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> j) => StudentProfile(
        name: j['name'] as String,
        studentId: j['studentId'] as String,
        department: j['department'] as String,
        semester: j['semester'] as String,
        email: j['email'] as String,
      );
}
