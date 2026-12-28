// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unn_mobile/core/constants/date_pattern.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';
import 'package:unn_mobile/core/misc/user/user_functions.dart';
import 'package:unn_mobile/core/models/dialog/base_dialog_info.dart';
import 'package:unn_mobile/core/viewmodels/main_page/chat/chat_inside_view_model.dart';
import 'package:unn_mobile/shared/ui/layout/adaptive_app_bar.dart';
import 'package:unn_mobile/ui/views/base_view.dart';
import 'package:unn_mobile/ui/views/main_page/chat/widgets/message_group.dart';
import 'package:unn_mobile/ui/views/main_page/chat/widgets/send_field.dart';

class ChatInside extends StatefulWidget {
  const ChatInside({this.chatId, this.initialDialog, super.key});

  final int? chatId;
  final BaseDialogInfo? initialDialog;
  @override
  State<ChatInside> createState() => _ChatInsideState();
}

class _ChatInsideState extends State<ChatInside> {
  final scrollController = ScrollController();
  final newMessagesKey = GlobalKey();
  bool hasScrolledOnce = false;

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BaseView<ChatInsideViewModel>(
    builder: (context, model, child) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !hasScrolledOnce &&
            model.dialog != null &&
            model.unreadMessagesCount > 0 &&
            scrollController.hasClients) {
          final renderBox =
              newMessagesKey.currentContext?.findRenderObject() as RenderBox?;
          if (renderBox != null) {
            scrollController.position.ensureVisible(
              renderBox,
              alignment: 0.8,
              duration: Duration.zero,
            );
            hasScrolledOnce = true;
          }
        }
      });

      final avatarUrl = model.dialog?.avatarUrl;
      final dialogTitle = model.dialog?.title;

      return Scaffold(
        bottomNavigationBar: SendField(model: model),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        appBar: AdaptiveAppBar(
          leading: BackButton(onPressed: () => GoRouter.of(context).pop()),
          actions: [
            model.isBusy
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  )
                : IconButton(
                    onPressed: () async {
                      await model.init(
                        widget.chatId,
                        initialDialog: widget.initialDialog,
                      );
                    },
                    tooltip: 'Обновить переписку',
                    icon: const Icon(Icons.refresh),
                  ),
          ],
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Avatar(avatarUrl: avatarUrl, dialogTitle: dialogTitle),
              ),
              Expanded(
                child: Text(
                  dialogTitle ??
                      (model.isBusy ? 'Загрузка…' : 'Диалог недоступен'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        body: Builder(
          builder: (context) {
            if (model.isBusy && model.messages.isEmpty) {
              return const Center(
                child: SizedBox(
                  height: 40,
                  width: 40,
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (model.hasError && model.messages.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Не удалось загрузить переписку',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return NotificationListener<ScrollEndNotification>(
              onNotification: (notification) {
                final metrics = notification.metrics;
                if (metrics.maxScrollExtent - metrics.pixels < 100) {
                  model.loadMoreMessages();
                }
                return true;
              },
              child: SingleChildScrollView(
                controller: scrollController,
                reverse: true,
                child: Column(
                  verticalDirection: VerticalDirection.up,
                  children: [
                    for (final messageDateGroup in model.messages) ...[
                      for (final messageGroup in messageDateGroup) ...[
                        if (messageGroup.any(
                          (m) => m.messageId == model.lastReadMessageId,
                        ))
                          _buildNewMessagesBar(),
                        MessageGroup(
                          currentUserId: model.currentUserId,
                          messages: messageGroup,
                          chatModel: model,
                        ),
                      ],
                      Align(
                        child: Container(
                          alignment: Alignment.center,
                          child: Text(
                            messageDateGroup.firstOrNull?.firstOrNull?.dateTime
                                    .format(DatePattern.dMMMM) ??
                                'Нет даты (?)',
                          ),
                        ),
                      ),
                    ],
                    if (model.messages.isNotEmpty &&
                        model.lastReadMessageId == null)
                      _buildNewMessagesBar(),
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
      );
    },
    onModelReady: (model) {
      model.init(widget.chatId, initialDialog: widget.initialDialog);
    },
    onDispose: (model) {
      model.dispose();
    },
  );

  Widget _buildNewMessagesBar() => Padding(
    key: newMessagesKey,
    padding: const EdgeInsets.only(top: 6.0, bottom: 10.0),
    child: Container(
      padding: const EdgeInsets.all(2.0),
      color: Colors.grey.shade300,
      child: const Align(
        alignment: Alignment.center,
        child: Text('Непрочитанные сообщения'),
      ),
    ),
  );
}

class Avatar extends StatelessWidget {
  const Avatar({required this.avatarUrl, required this.dialogTitle, super.key});

  final String? avatarUrl;
  final String? dialogTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      foregroundImage: avatarUrl?.isNotEmpty ?? false
          ? CachedNetworkImageProvider(avatarUrl!)
          : null,
      child: avatarUrl?.isEmpty ?? true
          ? FittedBox(
              fit: BoxFit.cover,
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: Text(
                  generateInitials(dialogTitle?.split(' ') ?? []),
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
