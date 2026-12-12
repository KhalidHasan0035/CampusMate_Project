import 'package:campusmate/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatTime converts 24h to 12h', () {
    expect(formatTime('00:15'), '12:15 AM');
    expect(formatTime('09:00'), '09:00 AM');
    expect(formatTime('13:45'), '01:45 PM');
  });

  test('formatDate formats correctly', () {
    expect(formatDate(DateTime(2026, 10, 5)), '05 Oct 2026');
  });

  test('dueLabel describes deadlines', () {
    final now = DateTime(2026, 10, 10, 12);
    expect(dueLabel(DateTime(2026, 10, 10), now: now), 'Due today');
    expect(dueLabel(DateTime(2026, 10, 11), now: now), 'Due tomorrow');
    expect(dueLabel(DateTime(2026, 10, 14), now: now), 'Due in 4 days');
    expect(dueLabel(DateTime(2026, 10, 8), now: now), 'Overdue by 2 days');
  });
}
