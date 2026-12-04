// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/features/people/domain/person_preview.dart';
import 'package:unn_mobile/features/people/domain/person_search_mode.dart';

extension PersonSearchModePresentation on PersonSearchMode {
  String get label => switch (this) {
    PersonSearchMode.students => 'Студенты',
    PersonSearchMode.employees => 'Сотрудники',
  };

  String get emptyTitle => switch (this) {
    PersonSearchMode.students => 'Поиск студентов',
    PersonSearchMode.employees => 'Поиск сотрудников',
  };
}

String formatPersonDescription(PersonPreview person) => switch (person) {
  StudentPreview(:final eduGroup, :final faculty) => [
    eduGroup,
    faculty,
  ].where((value) => value.trim().isNotEmpty).join(' · '),
  EmployeePreview(:final positions) =>
    positions
        .map(
          (position) => [
            position.jobTitle,
            ...position.departments.map(
              (department) => department.shortTitle.isNotEmpty
                  ? department.shortTitle
                  : department.title,
            ),
          ].where((value) => value.trim().isNotEmpty).join(' · '),
        )
        .where((value) => value.isNotEmpty)
        .toSet()
        .join('\n'),
};
