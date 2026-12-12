class Course {
  final String id;
  final String code;
  final String name;
  final double credit;
  final String teacher;
  final String? grade;

  const Course({
    required this.id,
    required this.code,
    required this.name,
    required this.credit,
    this.teacher = '',
    this.grade,
  });

  Course copyWith({
    String? code,
    String? name,
    double? credit,
    String? teacher,
    String? grade,
    bool clearGrade = false,
  }) {
    return Course(
      id: id,
      code: code ?? this.code,
      name: name ?? this.name,
      credit: credit ?? this.credit,
      teacher: teacher ?? this.teacher,
      grade: clearGrade ? null : (grade ?? this.grade),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'credit': credit,
        'teacher': teacher,
        'grade': grade,
      };

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        id: j['id'] as String,
        code: j['code'] as String,
        name: j['name'] as String,
        credit: (j['credit'] as num).toDouble(),
        teacher: (j['teacher'] as String?) ?? '',
        grade: j['grade'] as String?,
      );
}
