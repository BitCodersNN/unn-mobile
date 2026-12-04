// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:flutter/material.dart';
import 'package:unn_mobile/features/materials/domain/semester.dart';
import 'package:unn_mobile/features/materials/presentation/materials_formatter.dart';
import 'package:unn_mobile/shared/ui/navigation/period_navigation.dart';

class SemesterSelector extends StatelessWidget {
  final List<Semester> semesters;
  final Semester? currentSemester;
  final int? currentSemesterIndex;
  final bool isBusy;
  final bool enabled;
  final ValueChanged<int> onSemesterSelected;

  const SemesterSelector({
    required this.semesters,
    required this.currentSemester,
    required this.currentSemesterIndex,
    required this.isBusy,
    required this.enabled,
    required this.onSemesterSelected,
    super.key,
  });

  Future<void> _selectSemester(BuildContext context) async {
    final selected = await showConfirmationDialog<int>(
      context: context,
      title: 'Выберите семестр',
      actions: [
        for (final (index, semester) in semesters.indexed)
          AlertDialogAction(
            key: index,
            label: semester.fullLabel,
            isDefaultAction: index == currentSemesterIndex,
          ),
      ],
      cancelLabel: 'Отмена',
      shrinkWrap: true,
      initialSelectedActionKey: currentSemesterIndex,
    );
    if (selected != null && context.mounted) {
      onSemesterSelected(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semester = currentSemester;
    final index = currentSemesterIndex;
    final canChange = enabled && !isBusy && semesters.isNotEmpty;
    return PeriodNavigation(
      onPrevious: canChange && index != null && index > 0
          ? () => onSemesterSelected(index - 1)
          : null,
      onNext: canChange && index != null && index < semesters.length - 1
          ? () => onSemesterSelected(index + 1)
          : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: isBusy && semester == null
            ? const Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator.adaptive(),
                ),
              )
            : TextButton(
                onPressed: canChange ? () => _selectSemester(context) : null,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      semester == null
                          ? 'Выбрать семестр'
                          : semester.semesterTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (semester != null)
                      Text(
                        semester.academicYearLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
