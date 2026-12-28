// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/core/misc/haptic_utils.dart';
import 'package:unn_mobile/core/models/feed/rating_list.dart';
import 'package:unn_mobile/core/services/interfaces/feed/reaction_rating_list_service.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/feed_reactions_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/reaction_view_model.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/feed_action_style.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/feed_user_list_sheet.dart';
import 'package:unn_mobile/ui/widgets/swipe_pager.dart';

Future<void> showFeedReactionsForViewModel(
  BuildContext context,
  ReactionViewModel? reactionViewModel,
) async {
  final voteKeySigned = reactionViewModel?.voteKeySigned;
  if (voteKeySigned == null || voteKeySigned.isEmpty) {
    return;
  }
  await showFeedReactions(
    context,
    voteKeySigned: voteKeySigned,
    initialCounts: reactionViewModel?.reactionCounts,
  );
}

Future<void> showFeedReactions(
  BuildContext context, {
  required String voteKeySigned,
  Map<ReactionType, int>? initialCounts,
}) => showFeedUserListSheet(
  context,
  builder: (_) => FeedReactionsSheet(
    voteKeySigned: voteKeySigned,
    initialCounts: initialCounts,
    service: Injector.appInstance.get<ReactionRatingListService>(),
  ),
);

class FeedReactionsSheet extends StatefulWidget {
  final String voteKeySigned;
  final Map<ReactionType, int>? initialCounts;
  final ReactionRatingListService service;

  const FeedReactionsSheet({
    required this.voteKeySigned,
    required this.service,
    this.initialCounts,
    super.key,
  });

  @override
  State<FeedReactionsSheet> createState() => _FeedReactionsSheetState();
}

class _FeedReactionsSheetState extends State<FeedReactionsSheet> {
  static const String _emptyTitle = 'Реакций пока нет';
  static const String _emptyAllCaption =
      'Здесь появятся пользователи, оставившие реакцию';
  static const String _errorTitle = 'Не удалось загрузить реакции';

  late final FeedReactionsViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = FeedReactionsViewModel(
      widget.service,
      widget.voteKeySigned,
      initialCounts: widget.initialCounts,
    );
    unawaited(_model.init());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BaseView<FeedReactionsViewModel>(
    model: _model,
    builder: (context, model, _) => FeedUserListModalSheet(
      title: 'Реакции',
      metricIcon: Icons.favorite_border_rounded,
      metricCount: model.totalCount > 0 ? model.totalCount : null,
      child: _buildBody(context, model),
    ),
  );

  Widget _buildBody(BuildContext context, FeedReactionsViewModel model) {
    final tabs = model.filterTabs;
    if (tabs.isEmpty) {
      return FeedPaginatedUserList(
        itemCount: 0,
        itemBuilder: (_, _) => throw StateError('Unreachable'),
        isLoading: model.isInitializing,
        hasMore: false,
        hasError: model.hasCountsError,
        onLoadMore: model.init,
        emptyIcon: Icons.favorite_border_rounded,
        emptyTitle: _emptyTitle,
        emptyCaption: _emptyAllCaption,
        errorTitle: _errorTitle,
      );
    }

    return Column(
      children: [
        _ReactionFilterBar(
          tabs: tabs,
          selected: model.selectedReaction,
          countFor: model.countFor,
          onSelected: (filter) {
            triggerHaptic(HapticIntensity.selection);
            unawaited(model.selectFilter(filter));
          },
        ),
        Expanded(
          child: SwipePager(
            key: ValueKey(Object.hashAll(tabs)),
            selectedPage: model.selectedTabIndex,
            itemCount: tabs.length,
            onUserPageChanged: (index) {
              if (index >= 0 && index < tabs.length) {
                unawaited(model.selectFilter(tabs[index]));
              }
            },
            itemBuilder: (context, index) {
              final filter = tabs[index];
              final users = model.usersFor(filter);
              return FeedPaginatedUserList(
                itemCount: users.length,
                itemBuilder: (_, itemIndex) {
                  final entry = users[itemIndex];
                  return FeedUserListItem(
                    key: ValueKey((
                      entry.user.bitrixId,
                      entry.reaction,
                      itemIndex,
                    )),
                    user: entry.user,
                    trailing: Tooltip(
                      message: entry.reaction.caption,
                      child: Image.asset(
                        entry.reaction.assetName,
                        width: 24,
                        height: 24,
                      ),
                    ),
                  );
                },
                isLoading: model.isLoadingFor(filter),
                hasMore: model.hasMoreFor(filter),
                hasError: model.hasErrorFor(filter),
                onLoadMore: () => model.loadNextPageFor(filter),
                onRetry: () => model.retry(filter),
                emptyIcon: Icons.favorite_border_rounded,
                emptyTitle: _emptyTitle,
                emptyCaption: filter == null
                    ? _emptyAllCaption
                    : 'Реакцию «${filter.caption}» пока никто не поставил',
                errorTitle: _errorTitle,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ReactionFilterBar extends StatelessWidget {
  final List<ReactionType?> tabs;
  final ReactionType? selected;
  final int Function(ReactionType?) countFor;
  final ValueChanged<ReactionType?> onSelected;

  const _ReactionFilterBar({
    required this.tabs,
    required this.selected,
    required this.countFor,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = tabs[index];
          final isSelected = filter == selected;
          final count = countFor(filter);
          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: feedActionBorderRadius,
              onTap: () => onSelected(filter),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: feedReactionBackgroundColor(
                    colors,
                    isSelected: isSelected,
                  ),
                  borderRadius: feedActionBorderRadius,
                  border: Border.all(
                    color: isSelected
                        ? colors.primary.withValues(alpha: 0.45)
                        : colors.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (filter == null)
                      Text(
                        'Все',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isSelected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    else
                      Image.asset(filter.assetName, width: 20, height: 20),
                    const SizedBox(width: 6),
                    Text(
                      count.toString(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
