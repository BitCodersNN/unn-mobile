// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:io';

import 'package:unn_mobile/features/materials/domain/semester.dart';
import 'package:unn_mobile/features/materials/domain/study_course.dart';
import 'package:unn_mobile/features/materials/domain/study_material.dart';
import 'package:unn_mobile/features/materials/domain/webinar.dart';

abstract interface class MaterialsRepository {
  Future<List<Semester>?> getSemesters();
  Future<List<StudyCourse>?> getCourses({required Semester semester});
  Future<List<Webinar>?> getWebinars({required Semester semester});
  Future<File?> downloadFile({required StudyFile file, bool force = false});
}
