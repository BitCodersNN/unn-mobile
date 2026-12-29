// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/core/constants/date_pattern.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/week_range.dart';
import 'package:unn_mobile/core/models/schedule/schedule_filter.dart';
import 'package:unn_mobile/core/models/schedule/schedule_search_suggestion_item.dart';
import 'package:unn_mobile/ui/widgets/search/search_controller.dart';
import 'package:unn_mobile/ui/widgets/search/search_field.dart';

class ScheduleControls extends StatelessWidget implements PreferredSizeWidget {
  final WeekRange week;
  final int weekNumber;
  final List<IdType> types;
  final AppSearchController<ScheduleSearchSuggestionItem> search;
  final VoidCallback previousWeek;
  final VoidCallback nextWeek;
  final ValueChanged<IdType> onTypeChanged;

  const ScheduleControls({
    required this.week,
    required this.weekNumber,
    required this.types,
    required this.search,
    required this.previousWeek,
    required this.nextWeek,
    required this.onTypeChanged,
    super.key,
  });

  @override
  Size get preferredSize => const Size.fromHeight(112);

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: SizedBox(
      height: preferredSize.height,
      child: Column(
        children: [
          Expanded(
            child: search.isOpen
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: SearchField<ScheduleSearchSuggestionItem>(
                      controller: search,
                      hintText: 'Группа, фамилия, предмет...',
                    ),
                  )
                : _weekSelector(context),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TabBar(
              tabAlignment: TabAlignment.center,
              isScrollable: true,
              tabs: [for (final type in types) Tab(text: type.displayName)],
              onTap: (index) => onTypeChanged(types[index]),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _weekSelector(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              IconButton(
                onPressed: previousWeek,
                tooltip: 'Предыдущая неделя',
                // Совмещаем край треугольника с началом заголовка.
                padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 12, 8),
                icon: const Icon(Icons.arrow_left),
                iconSize: 32,
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${week.start.format(DatePattern.dMMM)} - ${week.end.format(DatePattern.dMMM)}',
                    style: theme.textTheme.titleLarge,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                  ),
                ),
              ),
              IconButton(
                onPressed: nextWeek,
                tooltip: 'Следующая неделя',
                padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
                icon: const Icon(Icons.arrow_right),
                iconSize: 32,
              ),
            ],
          ),
        ),
        Text.rich(
          TextSpan(
            text: 'неделя $weekNumber',
            children: [
              if (week.weekOffset == 0)
                TextSpan(
                  text: ' · текущая',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
