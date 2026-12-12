import 'package:flutter/material.dart';

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Example: 12 Oct 2026
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

/// Converts "14:30" to "02:30 PM".
String formatTime(String hhmm) {
  final parts = hhmm.split(':');
  var h = int.parse(parts[0]);
  final m = parts[1];
  final suffix = h >= 12 ? 'PM' : 'AM';
  h = h % 12;
  if (h == 0) h = 12;
  return '${h.toString().padLeft(2, '0')}:$m $suffix';
}

String toHHmm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay fromHHmm(String s) {
  final p = s.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}

int minutesOf(TimeOfDay t) => t.hour * 60 + t.minute;

/// Whole days from today until [due] (negative if already past).
int daysUntil(DateTime due, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final a = DateTime.utc(due.year, due.month, due.day);
  final b = DateTime.utc(n.year, n.month, n.day);
  return a.difference(b).inDays;
}

String dueLabel(DateTime due, {DateTime? now}) {
  final d = daysUntil(due, now: now);
  if (d < 0) return 'Overdue by ${-d} day${-d == 1 ? '' : 's'}';
  if (d == 0) return 'Due today';
  if (d == 1) return 'Due tomorrow';
  return 'Due in $d days';
}

String newId() => DateTime.now().microsecondsSinceEpoch.toString();
