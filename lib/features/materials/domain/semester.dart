// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

class Semester implements Comparable<Semester> {
  final int semester;
  final int year;

  const Semester({required this.semester, required this.year});

  @override
  int compareTo(Semester other) {
    if (year != other.year) {
      return year.compareTo(other.year);
    }
    return other.semester.compareTo(semester);
  }

  bool contains(DateTime date) {
    final (start, end) = switch (semester) {
      1 => (
        DateTime(year, DateTime.september),
        DateTime(year + 1, DateTime.february),
      ),
      2 => (
        DateTime(year, DateTime.february),
        DateTime(year, DateTime.july, 16),
      ),
      _ => throw ArgumentError.value(semester, 'semester', 'Expected 1 or 2'),
    };
    return date.isAfter(start) && date.isBefore(end);
  }

  @override
  bool operator ==(Object other) =>
      other is Semester && other.semester == semester && other.year == year;

  @override
  int get hashCode => Object.hash(semester, year);
}
