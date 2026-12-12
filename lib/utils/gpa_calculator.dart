import '../models/course.dart';

/// GPA logic (4.00 scale, commonly used by universities in Bangladesh).
class GpaCalculator {
  static const Map<String, double> gradePoints = {
    'A+': 4.00,
    'A': 3.75,
    'A-': 3.50,
    'B+': 3.25,
    'B': 3.00,
    'B-': 2.75,
    'C+': 2.50,
    'C': 2.25,
    'D': 2.00,
    'F': 0.00,
  };

  static List<String> get grades => gradePoints.keys.toList();

  /// Returns null when no course has a grade yet.
  static double? calculate(List<Course> courses) {
    double points = 0;
    double credits = 0;
    for (final c in courses) {
      final g = c.grade;
      if (g == null) continue;
      final gp = gradePoints[g];
      if (gp == null) continue;
      points += gp * c.credit;
      credits += c.credit;
    }
    if (credits == 0) return null;
    return points / credits;
  }

  static double gradedCredits(List<Course> courses) {
    double credits = 0;
    for (final c in courses) {
      if (c.grade != null && gradePoints.containsKey(c.grade)) {
        credits += c.credit;
      }
    }
    return credits;
  }
}
