import 'package:campusmate/models/course.dart';
import 'package:campusmate/utils/gpa_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GpaCalculator', () {
    test('returns null when no grades are set', () {
      final courses = [
        const Course(id: '1', code: 'CSE 101', name: 'Intro', credit: 3),
      ];
      expect(GpaCalculator.calculate(courses), isNull);
    });

    test('calculates weighted GPA correctly', () {
      final courses = [
        const Course(id: '1', code: 'A', name: 'A', credit: 3, grade: 'A+'),
        const Course(id: '2', code: 'B', name: 'B', credit: 3, grade: 'B'),
      ];
      // (4.00*3 + 3.00*3) / 6 = 3.50
      expect(GpaCalculator.calculate(courses), closeTo(3.5, 0.0001));
    });

    test('ignores courses without a grade', () {
      final courses = [
        const Course(id: '1', code: 'A', name: 'A', credit: 3, grade: 'A'),
        const Course(id: '2', code: 'B', name: 'B', credit: 3),
      ];
      expect(GpaCalculator.calculate(courses), closeTo(3.75, 0.0001));
      expect(GpaCalculator.gradedCredits(courses), 3);
    });
  });
}
