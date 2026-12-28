// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:provider/provider.dart';
import 'package:unn_mobile/app/navigation/chat_navigation.dart';
import 'package:unn_mobile/core/constants/date_pattern.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';
import 'package:unn_mobile/core/misc/user/user_functions.dart';
import 'package:unn_mobile/core/models/dialog/base_dialog_info.dart';
import 'package:unn_mobile/core/models/dialog/dialog.dart' as d;
import 'package:unn_mobile/core/models/dialog/preview_dialog.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/core/viewmodels/main_page/chat/chat_screen_view_model.dart';
import 'package:unn_mobile/shared/ui/layout/list_detail_layout.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
import 'package:unn_mobile/ui/views/main_page/chat/widgets/unread_badge.dart';
import 'package:unn_mobile/ui/views/main_page/widgets/main_page_app_bar.dart';

class ChatScreenView extends StatelessWidget {
  final Widget detail;
  final bool hasSelection;
  final int? selectedChatId;
  final BaseDialogInfo? selectedDialog;

  const ChatScreenView({
    required this.detail,
    required this.hasSelection,
    this.selectedChatId,
    this.selectedDialog,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = context
        .read<MainPageRoutesViewModelsFactory>()
        .getOrCreate<ChatScreenViewModel>();
    return BaseView<ChatScreenViewModel>(
      builder: (context, model, child) => ListDetailLayout(
        hasSelection: hasSelection,
        minListWidth: 320,
        minDetailWidth: 360,
        detail: detail,
        list: Scaffold(
          appBar: buildMainPageAppBar(
            context,
            title: 'Сообщения',
            allowSideActions: !hasSelection,
            actions: [
              if (!model.isBusy)
                SearchAnchor(
                  builder: (context, controller) => IconButton(
                    onPressed: () {
                      controller.openView();
                    },
                    icon: const Icon(Icons.search),
                  ),
                  suggestionsBuilder: (context, controller) async {
                    final suggestions = await model.getSuggestions(
                      controller.text,
                    );
                    return suggestions.map(
                      (e) => searchItemTile(context, e, controller),
                    );
                  },
                ),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (model.isBusy && model.dialogs.isEmpty) {
                return const Center(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              if (model.hasError && model.dialogs.isEmpty) {
                return Center(
                  child: Column(
                    children: [
                      const Text('Не удалось загрузить'),
                      TextButton(
                        onPressed: () {
                          model.init();
                        },
                        child: const Text('Повторить загрузку'),
                      ),
                    ],
                  ),
                );
              }
              return NotificationListener<ScrollEndNotification>(
                onNotification: (e) {
                  if (e.metrics.maxScrollExtent - e.metrics.pixels < 20.0 &&
                      model.hasMoreDialogs) {
                    model.loadMore();
                  }
                  return true;
                },
                child: RefreshIndicator(
                  onRefresh: () async => await model.init(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      for (final dialog in model.dialogs)
                        DialogInfo(
                          dialog: dialog,
                          selected:
                              hasSelection &&
                              (dialog.chatId == selectedChatId ||
                                  dialog.dialogId.stringValue ==
                                      selectedDialog?.dialogId.stringValue),
                        ),
                      if (model.hasError) const Text('Не удалось загрузить'),
                      if (model.isBusy)
                        const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      model: viewModel,
      onModelReady: (model) => model.ensureLoaded(),
    );
  }

  Widget searchItemTile(
    BuildContext context,
    PreviewDialog dialog,
    SearchController controller,
  ) {
    final theme = Theme.of(context);

    return ListTile(
      leading: _DialogAvatar(dialog),
      title: Text(
        dialog.title,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium,
      ),
      enableFeedback: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      onTap: () {
        controller.closeView('');
        openConversation(context, dialog);
      },
    );
  }
}

class DialogInfo extends StatelessWidget {
  DialogInfo({required this.dialog, required this.selected, super.key});

  final d.Dialog dialog;
  final HtmlUnescape _unescaper = HtmlUnescape();

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previewMessage = dialog.previewMessage;

    String formatDateLabel(DateTime date) {
      if (date.isSameDate(DateTime.now())) {
        return date.format(DatePattern.hhmm);
      }
      return date.format(DatePattern.e);
    }

    return ListTile(
      selected: selected,
      selectedTileColor: theme.colorScheme.primaryContainer.withValues(
        alpha: 0.45,
      ),
      leading: _DialogAvatar(dialog),
      title: Row(
        children: [
          Expanded(
            child: Text(
              dialog.title,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 2),
            child: Text(
              formatDateLabel(previewMessage.dateTime),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
              ),
            ),
          ),
        ],
      ),
      subtitle: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              _unescaper.convert(previewMessage.text),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          if (dialog.unreadMessagesCount > 0)
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 2),
              child: UnreadBadge(unreadCount: dialog.formatUnreadCount),
            ),
        ],
      ),
      enableFeedback: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      onTap: () {
        if (!selected) {
          openConversation(context, dialog);
        }
      },
    );
  }
}

class ChatPlaceholder extends StatelessWidget {
  const ChatPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerLow,
      child: Center(
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.forum_outlined,
                size: 44,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Выберите диалог',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogAvatar extends StatelessWidget {
  final BaseDialogInfo dialog;

  const _DialogAvatar(this.dialog);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: 26,
      foregroundImage: dialog.avatarUrl.isNotEmpty
          ? CachedNetworkImageProvider(dialog.avatarUrl)
          : null,
      child: dialog.avatarUrl.isEmpty
          ? FittedBox(
              fit: BoxFit.cover,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Text(
                  generateInitials(dialog.title.split(' ')),
                  style: theme.textTheme.headlineSmall!.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
