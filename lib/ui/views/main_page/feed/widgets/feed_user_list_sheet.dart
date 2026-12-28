// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:unn_mobile/core/misc/haptic_utils.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/paginated_user_list_view_model.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
import 'package:unn_mobile/ui/views/main_page/feed/functions/feed_navigation.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/feed_metric_button.dart';
import 'package:unn_mobile/ui/views/main_page/feed/widgets/feed_user_list_tile.dart';
import 'package:unn_mobile/ui/widgets/app_modal_sheet.dart';
import 'package:unn_mobile/ui/widgets/empty_state_widget.dart';
import 'package:unn_mobile/ui/widgets/sheets/app_bottom_sheet.dart';

Future<void> showFeedUserListSheet(
  BuildContext context, {
  required WidgetBuilder builder,
}) async {
  triggerHaptic(HapticIntensity.selection);
  final userId = await showAppBottomSheet<int>(
    context,
    heightFactor: 0.85,
    constraints: const BoxConstraints(maxWidth: 640),
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: builder,
  );
  if (userId != null && context.mounted) {
    await openFeedUserProfile(context, userId);
  }
}

class FeedUserListModalSheet extends StatelessWidget {
  final String title;
  final IconData? metricIcon;
  final int? metricCount;
  final Widget child;

  const FeedUserListModalSheet({
    required this.title,
    required this.child,
    this.metricIcon,
    this.metricCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) => AppModalSheet(
    title: title,
    leading: metricIcon != null && metricCount != null
        ? Padding(
            padding: const EdgeInsets.only(left: 8),
            child: FeedMetricButton(
              icon: metricIcon,
              count: metricCount,
              label: title,
              backgroundColor: Colors.transparent,
            ),
          )
        : null,
    child: child,
  );
}

class FeedUserListItem {
  final Key? key;
  final UserShortInfo user;
  final String? subtitle;
  final Widget? trailing;

  const FeedUserListItem({
    required this.user,
    this.key,
    this.subtitle,
    this.trailing,
  });
}

typedef FeedUserListItemBuilder = FeedUserListItem Function(
  BuildContext context,
  int index,
);

class FeedPaginatedUserList extends StatefulWidget {
  final int itemCount;
  final FeedUserListItemBuilder itemBuilder;
  final bool isLoading;
  final bool hasMore;
  final bool hasError;
  final Future<void> Function() onLoadMore;
  final Future<void> Function()? onRetry;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyCaption;
  final String errorTitle;

  const FeedPaginatedUserList({
    required this.itemCount,
    required this.itemBuilder,
    required this.isLoading,
    required this.hasMore,
    required this.hasError,
    required this.onLoadMore,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyCaption,
    required this.errorTitle,
    this.onRetry,
    super.key,
  });

  @override
  State<FeedPaginatedUserList> createState() => _FeedPaginatedUserListState();
}

class _FeedPaginatedUserListState extends State<FeedPaginatedUserList> {
  static const String _errorCaption = 'Нажмите на значок, чтобы повторить';
  static const double _preloadExtent = 240;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadIfNeeded);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadIfNeeded() {
    if (mounted &&
        !widget.hasError &&
        !widget.isLoading &&
        widget.hasMore &&
        _scrollController.hasClients &&
        _scrollController.position.extentAfter < _preloadExtent) {
      unawaited(widget.onLoadMore());
    }
  }

  Future<void> _retry() => (widget.onRetry ?? widget.onLoadMore)();

  @override
  Widget build(BuildContext context) {
    final itemCount = widget.itemCount;
    if (itemCount > 0 &&
        widget.hasMore &&
        !widget.isLoading &&
        !widget.hasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadIfNeeded());
    }

    if (itemCount == 0) {
      if (widget.isLoading) {
        return const Center(child: CircularProgressIndicator.adaptive());
      }
      return EmptyStateWidget(
        icon: widget.hasError ? Icons.cloud_off_rounded : widget.emptyIcon,
        title: widget.hasError ? widget.errorTitle : widget.emptyTitle,
        caption: widget.hasError ? _errorCaption : widget.emptyCaption,
        onIconTap: widget.hasError ? () => unawaited(_retry()) : null,
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: itemCount + (widget.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == itemCount) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: widget.isLoading
                ? const Center(child: CircularProgressIndicator.adaptive())
                : TextButton.icon(
                    onPressed: () => unawaited(
                      widget.hasError ? _retry() : widget.onLoadMore(),
                    ),
                    icon: Icon(
                      widget.hasError
                          ? Icons.refresh_rounded
                          : Icons.expand_more_rounded,
                    ),
                    label: Text(
                      widget.hasError ? 'Повторить загрузку' : 'Показать ещё',
                    ),
                  ),
          );
        }

        final item = widget.itemBuilder(context, index);
        final user = item.user;
        return FeedUserListTile(
          key: item.key,
          user: user,
          subtitle: item.subtitle,
          trailing: item.trailing,
          onTap: user.bitrixId == null
              ? null
              : () {
                  triggerHaptic(HapticIntensity.selection);
                  Navigator.of(context).pop(user.bitrixId);
                },
        );
      },
    );
  }
}

class PaginatedUserListSheet extends StatefulWidget {
  final PaginatedUserListViewModel<UserShortInfo> Function() createModel;
  final String title;
  final IconData icon;
  final String emptyTitle;
  final String emptyCaption;
  final String errorTitle;
  final String? Function(UserShortInfo user)? subtitleOf;
  final Widget? Function(UserShortInfo user)? trailingOf;

  const PaginatedUserListSheet({
    required this.createModel,
    required this.title,
    required this.icon,
    required this.emptyTitle,
    required this.emptyCaption,
    required this.errorTitle,
    this.subtitleOf,
    this.trailingOf,
    super.key,
  });

  @override
  State<PaginatedUserListSheet> createState() => _PaginatedUserListSheetState();
}

class _PaginatedUserListSheetState extends State<PaginatedUserListSheet> {
  late final PaginatedUserListViewModel<UserShortInfo> _model;

  @override
  void initState() {
    super.initState();
    _model = widget.createModel();
    unawaited(_model.loadNextPage());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BaseView<PaginatedUserListViewModel<UserShortInfo>>(
        model: _model,
        builder: (context, model, _) {
          final users = model.items;
          return FeedUserListModalSheet(
            title: widget.title,
            metricIcon: widget.icon,
            metricCount: model.totalCount,
            child: FeedPaginatedUserList(
              itemCount: users.length,
              itemBuilder: (_, index) {
                final user = users[index];
                return FeedUserListItem(
                  key: ObjectKey(user),
                  user: user,
                  subtitle: widget.subtitleOf?.call(user),
                  trailing: widget.trailingOf?.call(user),
                );
              },
              isLoading: model.isBusy,
              hasMore: model.hasMore,
              hasError: model.hasError,
              onLoadMore: model.loadNextPage,
              emptyIcon: widget.icon,
              emptyTitle: widget.emptyTitle,
              emptyCaption: widget.emptyCaption,
              errorTitle: widget.errorTitle,
            ),
          );
        },
      );
}
