// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/core/models/schedule/subject_type.dart';
import 'package:unn_mobile/features/materials/domain/webinar.dart';
import 'package:unn_mobile/shared/ui/lessons/lesson_card.dart';
import 'package:unn_mobile/shared/ui/lessons/lesson_detail.dart';
import 'package:unn_mobile/shared/ui/lessons/lesson_time_range.dart';
import 'package:unn_mobile/shared/ui/links/link_action.dart';
import 'package:unn_mobile/shared/ui/links/linkified_text.dart';
import 'package:unn_mobile/ui/unn_mobile_colors.dart';

class WebinarCard extends StatefulWidget {
  final Webinar webinar;
  final bool even;

  const WebinarCard({required this.webinar, this.even = false, super.key});

  @override
  State<WebinarCard> createState() => _WebinarCardState();
}

class _WebinarCardState extends State<WebinarCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return Semantics(
      expanded: _expanded,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _expanded = !_expanded),
        child: AnimatedCrossFade(
          duration: duration,
          reverseDuration: duration,
          sizeCurve: Curves.easeInOutCubic,
          firstCurve: Curves.easeInOut,
          secondCurve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          crossFadeState: _expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: _buildCard(context, expanded: false),
          secondChild: _buildCard(context, expanded: true),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, {required bool expanded}) {
    const horizontalPadding = 12.0;
    final theme = Theme.of(context);
    final webinar = widget.webinar;
    final stream = _trimmedOrNull(webinar.urlStream);
    final record = _trimmedOrNull(webinar.urlRecord);
    return LessonCard(
      backgroundColor: widget.even
          ? theme.alternatingSurfaceColor
          : theme.colorScheme.surface,
      accentColor: theme.getColorOfSubjectType(SubjectType.lab),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      horizontalPadding,
                      10,
                      8,
                      10,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          webinar.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (!expanded &&
                            (stream != null || record != null)) ...[
                          const SizedBox(height: 12),
                          _WebinarCollapsedLink(
                            url: stream ?? record!,
                            label: stream != null ? 'Трансляция' : 'Запись',
                          ),
                        ],
                        if (expanded) _WebinarExpandedDetails(webinar: webinar),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    0,
                    10,
                    horizontalPadding,
                    10,
                  ),
                  child: LessonTimeRange(
                    start: webinar.startTime,
                    end: webinar.endTime,
                  ),
                ),
              ],
            ),
          ),
          if (expanded && (stream != null || record != null))
            Padding(
              padding: const EdgeInsets.fromLTRB(
                horizontalPadding,
                4,
                horizontalPadding,
                12,
              ),
              child: _WebinarActionButtons(stream: stream, record: record),
            ),
        ],
      ),
    );
  }

  static String? _trimmedOrNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

class _WebinarCollapsedLink extends StatelessWidget {
  final String url;
  final String label;

  const _WebinarCollapsedLink({required this.url, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LinkAction(
      url: url,
      label: label,
      child: Text(
        url,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.primary,
          decoration: TextDecoration.underline,
          decorationColor: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _WebinarExpandedDetails extends StatelessWidget {
  final Webinar webinar;

  const _WebinarExpandedDetails({required this.webinar});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showDiscipline =
        webinar.discipline.isNotEmpty && webinar.discipline != webinar.title;
    final showComment = webinar.comment.trim().isNotEmpty;
    if (!showDiscipline && !showComment) {
      return const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDiscipline) ...[
          const SizedBox(height: 12),
          LessonDetail(
            icon: Icons.school_outlined,
            text: webinar.discipline,
            expanded: true,
          ),
        ],
        if (showComment) ...[
          const SizedBox(height: 12),
          LinkifiedText(
            text: webinar.comment,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}

class _WebinarActionButtons extends StatelessWidget {
  final String? stream;
  final String? record;

  const _WebinarActionButtons({required this.stream, required this.record});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stream != null)
          Expanded(
            child: _WebinarButton(
              url: stream!,
              label: 'Подключиться',
              icon: Icons.videocam_outlined,
            ),
          ),
        if (stream != null && record != null) const SizedBox(width: 8),
        if (record != null)
          Expanded(
            child: _WebinarButton(
              url: record!,
              label: 'Запись',
              icon: Icons.play_circle_outline,
            ),
          ),
      ],
    ),
  );
}

class _WebinarButton extends StatelessWidget {
  final String url;
  final String label;
  final IconData icon;

  const _WebinarButton({
    required this.url,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return LinkAction(
      url: url,
      label: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
