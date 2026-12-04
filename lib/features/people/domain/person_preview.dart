// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

sealed class PersonPreview {
  final int userId;
  final String? fullname;
  final String? photoSrc;

  const PersonPreview({
    required this.userId,
    required this.fullname,
    required this.photoSrc,
  });
}

final class StudentPreview extends PersonPreview {
  final String eduGroup;
  final String faculty;

  const StudentPreview({
    required super.userId,
    required super.fullname,
    required super.photoSrc,
    required this.eduGroup,
    required this.faculty,
  });
}

final class DepartmentSummary {
  final String title;
  final String shortTitle;

  const DepartmentSummary({required this.title, required this.shortTitle});
}

final class EmployeePosition {
  final String jobTitle;
  final List<DepartmentSummary> departments;

  const EmployeePosition({required this.jobTitle, required this.departments});
}

final class EmployeePreview extends PersonPreview {
  final List<EmployeePosition> positions;

  const EmployeePreview({
    required super.userId,
    required super.fullname,
    required super.photoSrc,
    required this.positions,
  });
}
