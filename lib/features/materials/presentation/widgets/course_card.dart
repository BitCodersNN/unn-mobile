// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:unn_mobile/features/materials/domain/study_course.dart';
import 'package:unn_mobile/features/materials/domain/study_material.dart';
import 'package:unn_mobile/features/materials/presentation/widgets/material_item_tile.dart';
import 'package:unn_mobile/ui/widgets/count_badge.dart';
import 'package:unn_mobile/ui/widgets/expandable_card.dart';

class CourseCard extends StatelessWidget {
  final StudyCourse course;
  final bool even;
  final bool Function(StudyFile file) isDownloading;
  final Future<void> Function(StudyFile file) onDownloadFile;

  const CourseCard({
    required this.course,
    required this.isDownloading,
    required this.onDownloadFile,
    this.even = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpandableCard(
      key: PageStorageKey(course.discipline),
      title: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: even
                  ? theme.colorScheme.primary
                  : theme.colorScheme.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              course.discipline,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      trailing: CountBadge(count: course.materials.length),
      child: course.materials.isEmpty
          ? Text(
              'Материалы пока не добавлены',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                for (final material in course.materials)
                  MaterialItemTile(
                    material: material,
                    isDownloading:
                        material is StudyFile && isDownloading(material),
                    onDownload: material is StudyFile
                        ? () => unawaited(onDownloadFile(material))
                        : null,
                  ),
              ],
            ),
    );
  }
}
