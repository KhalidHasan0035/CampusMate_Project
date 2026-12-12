/// One class in the weekly routine. [start] and [end] are stored as "HH:mm".
class ClassSlot {
  final String id;
  final String day; // Sat, Sun, Mon, Tue, Wed, Thu
  final String course;
  final String start;
  final String end;
  final String room;

  const ClassSlot({
    required this.id,
    required this.day,
    required this.course,
    required this.start,
    required this.end,
    this.room = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'course': course,
        'start': start,
        'end': end,
        'room': room,
      };

  factory ClassSlot.fromJson(Map<String, dynamic> j) => ClassSlot(
        id: j['id'] as String,
        day: j['day'] as String,
        course: j['course'] as String,
        start: j['start'] as String,
        end: j['end'] as String,
        room: (j['room'] as String?) ?? '',
      );
}
