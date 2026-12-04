// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/features/materials/domain/semester.dart';
import 'package:unn_mobile/features/materials/domain/study_material.dart';

final class StudyCourse {
  final Semester semester;
  final String discipline;
  final String employeeLogin;
  final List<String> groups;
  final List<StudyMaterial> materials;

  const StudyCourse({
    required this.semester,
    required this.discipline,
    required this.employeeLogin,
    required this.groups,
    required this.materials,
  });
}
