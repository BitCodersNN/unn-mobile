// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:unn_mobile/features/materials/domain/study_material.dart';
import 'package:unn_mobile/features/materials/presentation/materials_formatter.dart';
import 'package:unn_mobile/shared/ui/attachments/attachment_tile.dart';
import 'package:unn_mobile/shared/ui/links/link_action.dart';
import 'package:unn_mobile/shared/ui/links/linkified_text.dart';

class MaterialItemTile extends StatelessWidget {
  final StudyMaterial material;
  final bool isDownloading;
  final VoidCallback? onDownload;

  const MaterialItemTile({
    required this.material,
    this.isDownloading = false,
    this.onDownload,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (material.comment.trim().isNotEmpty) ...[
          LinkifiedText(
            text: material.comment,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
        ],
        switch (material) {
          StudyFile(:final name, :final sizeInBytes) => Semantics(
            button: true,
            label: 'Скачать $name',
            child: GestureDetector(
              onTap: isDownloading ? null : onDownload,
              child: AttachmentTile(
                name: name.isEmpty ? 'Файл' : name,
                extension: path.extension(name).replaceFirst('.', ''),
                sizeText: formatMaterialFileSize(sizeInBytes),
                isDownloading: isDownloading,
              ),
            ),
          ),
          StudyLink(:final link) when link.isNotEmpty => LinkAction(
            url: link,
            label: material.comment.isNotEmpty ? material.comment : link,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.link_rounded, color: colors.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      link,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          StudyLink() => const SizedBox.shrink(),
        },
      ],
    );
  }
}
