class Notice {
  final String id;
  final String title;
  final String body;
  final DateTime date;

  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'date': date.toIso8601String(),
      };

  factory Notice.fromJson(Map<String, dynamic> j) => Notice(
        id: j['id'] as String,
        title: j['title'] as String,
        body: (j['body'] as String?) ?? '',
        date: DateTime.parse(j['date'] as String),
      );
}
