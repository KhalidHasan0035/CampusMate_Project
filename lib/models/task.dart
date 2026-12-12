class Task {
  final String id;
  final String title;
  final String courseCode;
  final DateTime dueDate;
  final bool done;

  const Task({
    required this.id,
    required this.title,
    this.courseCode = '',
    required this.dueDate,
    this.done = false,
  });

  Task copyWith({
    String? title,
    String? courseCode,
    DateTime? dueDate,
    bool? done,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      courseCode: courseCode ?? this.courseCode,
      dueDate: dueDate ?? this.dueDate,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'courseCode': courseCode,
        'dueDate': dueDate.toIso8601String(),
        'done': done,
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        title: j['title'] as String,
        courseCode: (j['courseCode'] as String?) ?? '',
        dueDate: DateTime.parse(j['dueDate'] as String),
        done: (j['done'] as bool?) ?? false,
      );
}
