// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/core/constants/changelog.dart';
import 'package:unn_mobile/core/misc/html_utils/html_widget_callbacks.dart';
import 'package:unn_mobile/ui/widgets/dialogs/changelog/changelog_release_card.dart';
import 'package:unn_mobile/ui/widgets/sheets/app_bottom_sheet.dart';

Future<void> showChangelogDialog(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      heightFactor: 0.9,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      builder: (_) => const ChangelogDialog(),
    );

class ChangelogDialog extends StatelessWidget {
  const ChangelogDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Что нового',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Новые возможности и улучшения',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Закрыть',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
    final footer = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextButton.icon(
              onPressed: () => htmlWidgetOnTapUrl('https://t.me/unn_mobile'),
              icon: const Icon(Icons.send_outlined, size: 18),
              label: const Text('Новости в Telegram'),
            ),
            const SizedBox(height: 4),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Понятно'),
            ),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = shouldScrollSheetSections(context, constraints);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!compact) header else const SizedBox.shrink(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  if (compact) SliverToBoxAdapter(child: header),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    sliver: SliverList.separated(
                      itemCount: filteredChangelog.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => ChangelogReleaseCard(
                        key: ValueKey(filteredChangelog[index].version),
                        release: filteredChangelog[index],
                        isLatest: index == 0,
                      ),
                    ),
                  ),
                  if (compact) SliverToBoxAdapter(child: footer),
                ],
              ),
            ),
            if (!compact) footer,
          ],
        );
      },
    );
  }
}
