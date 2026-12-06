// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/models/grade_book/mark_by_subject.dart';

abstract interface class MarkBySubjectProvider {
  /// Читает сохранённую зачётную книжку с оценками по семестрам.
  Future<Map<int, List<MarkBySubject>>?> readGradeBook();

  /// Сохраняет зачётную книжку с оценками по семестрам.
  Future<void> saveGradeBook(Map<int, List<MarkBySubject>>? gradeBook);
}
