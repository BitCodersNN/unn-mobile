// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:async';
import 'dart:io';

import 'package:unn_mobile/core/aggregators/interfaces/message_service_aggregator.dart';
import 'package:unn_mobile/core/misc/date_time_utilities/date_time_extensions.dart';
import 'package:unn_mobile/core/misc/demo_mode_status.dart';
import 'package:unn_mobile/core/misc/objects_with_pagination.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/common/file_data.dart';
import 'package:unn_mobile/core/models/dialog/base_dialog_info.dart';
import 'package:unn_mobile/core/models/dialog/dialog.dart';
import 'package:unn_mobile/core/models/dialog/message/enum/message_state.dart';
import 'package:unn_mobile/core/models/dialog/message/message.dart';
import 'package:unn_mobile/core/services/interfaces/common/online_request_service.dart';
import 'package:unn_mobile/core/viewmodels/base_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/chat/chat_screen_view_model.dart';

class ChatInsideViewModel extends BaseViewModel {
  final ChatScreenViewModel _dialogsViewModel;
  final MessageServiceAggregator _messagesAggregator;
  final CurrentUserSyncStorage _currentUserSyncStorage;
  final OnlineRequestService _onlineRequestService;

  BaseDialogInfo? _dialog;

  int? chatId;

  bool _hasError = false;

  int? _lastReadMessageId;

  int? get lastReadMessageId => _lastReadMessageId;

  final List<List<List<Message>>> _messages = [];

  final List<Message> _unpartitionedMessages = [];

  bool _hasMessagesBefore = false;

  bool _hasMessagesAfter = false;

  Timer? _refreshTimer;
  Future<void>? _pendingRefresh;
  Set<int> _lastReadBatch = const {};
  Message? _replyMessage;

  ChatInsideViewModel(
    this._dialogsViewModel,
    this._messagesAggregator,
    this._currentUserSyncStorage,
    this._onlineRequestService,
  );
  int? get currentUserId => _currentUserSyncStorage.currentUserData?.bitrixId;

  int get unreadMessagesCount =>
      (_dialog is Dialog) ? (_dialog! as Dialog).unreadMessagesCount : 0;

  BaseDialogInfo? get dialog => _dialog;
  bool get hasError => _hasError;

  bool get hasMessagesAfter => _hasMessagesAfter;

  bool get hasMessagesBefore => _hasMessagesBefore;

  Iterable<Iterable<Iterable<Message>>> get messages => _messages;

  Message? get replyMessage => _replyMessage;

  set replyMessage(Message? replyMessage) {
    _replyMessage = replyMessage;
    notifyListeners();
  }

  Future<PaginatedResult<Message>?> _fetchMessages({int? lastMessageId}) async {
    final dialog = _dialog;
    if (dialog == null || disposed) {
      return null;
    }
    final id = chatId;
    final page = await _onlineRequestService
        .executeAuthorized<PaginatedResult<Message>>(
          () => id == null
              ? _messagesAggregator.fetchByDialogId(
                  dialogId: dialog.dialogId.stringValue,
                )
              : _messagesAggregator.fetchByChatId(
                  chatId: id,
                  lastMessageId: lastMessageId,
                ),
        );
    if (disposed || page == null) {
      return null;
    }
    if (page is PaginatedResultWithChatId<Message>) {
      chatId = page.chatId;
    }
    if (chatId != null && page.items.isNotEmpty) {
      await _readMessages(chatId!, page.items, latest: lastMessageId == null);
    }
    return disposed ? null : page;
  }

  Future<void> _refreshMessages() async {
    final messages = await _fetchMessages();
    if (messages == null) {
      _hasError = true;
      return;
    }
    _hasError = false;
    final updatedIds = messages.items.map((m) => m.messageId).toSet();
    _unpartitionedMessages
      ..removeWhere((m) => updatedIds.contains(m.messageId))
      ..insertAll(0, messages.items.reversed);
    _messages
      ..clear()
      ..addAll(_partitionMessages(_unpartitionedMessages));
    await _dialogsViewModel.refreshPreviews();
    if (chatId != null) {
      _dialog = _dialogsViewModel.findDialog(chatId!) ?? _dialog;
    }
    notifyListeners();
  }

  FutureOr<void> init(int? chatId, {BaseDialogInfo? initialDialog}) =>
      busyCallAsync(() => _init(chatId, initialDialog));

  Future<void> loadMoreMessages() async {
    if (!_hasMessagesBefore || _unpartitionedMessages.isEmpty) {
      return;
    }
    await busyCallAsync(_loadMoreMessages);
  }

  Future<void> _loadMoreMessages() async {
    await _pendingRefresh;
    final messages = await _fetchMessages(
      lastMessageId: _unpartitionedMessages.last.messageId,
    );
    if (messages == null) {
      _hasError = true;
      return;
    }
    _unpartitionedMessages.addAll(messages.items);
    _messages
      ..clear()
      ..addAll(_partitionMessages(_unpartitionedMessages));
    _hasMessagesBefore = messages.hasNextPage;
  }

  void _scheduleRefresh() {
    _refreshTimer?.cancel();
    if (!disposed) {
      _refreshTimer = Timer(const Duration(seconds: 5), _poll);
    }
  }

  Future<void> _poll() async {
    try {
      if (!isBusy) {
        _pendingRefresh = _refreshMessages();
        await _pendingRefresh;
      }
    } finally {
      _pendingRefresh = null;
      _scheduleRefresh();
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  FutureOr<bool> sendFiles(Iterable<String> uris, {String? text}) =>
      _sendMessageWrapper<List<FileData>>(
        () => _messagesAggregator.sendFiles(
          chatId: chatId!,
          files: [for (final uri in uris) File(uri)],
          text: text,
        ),
      );

  FutureOr<bool> sendMessage(String text) async =>
      await _sendMessageWrapper<int>(
        () async => _replyMessage == null
            ? await _messagesAggregator.send(
                dialogId: _dialog?.dialogId.stringValue ?? '',
                text: text,
              )
            : await _messagesAggregator.reply(
                dialogId: _dialog?.dialogId.stringValue ?? '',
                text: text,
                replyMessageId: _replyMessage!.messageId,
              ),
      );

  Future<void> _init(int? id, BaseDialogInfo? initialDialog) async {
    _refreshTimer?.cancel();
    await _pendingRefresh;
    _hasError = false;
    _hasMessagesBefore = false;
    _hasMessagesAfter = false;
    _lastReadMessageId = null;
    chatId = id;
    _messages.clear();
    _unpartitionedMessages.clear();
    if (id != null && initialDialog == null) {
      await _dialogsViewModel.ensureLoaded();
    }
    _dialog = id == null
        ? initialDialog
        : _dialogsViewModel.findDialog(id) ?? initialDialog;
    final messages = await _fetchMessages();
    if (messages == null) {
      _hasError = true;
      return;
    }
    _unpartitionedMessages.addAll(messages.items.reversed);
    _messages.addAll(_partitionMessages(messages.items.reversed));
    _hasMessagesBefore = messages.hasPreviousPage;
    _hasMessagesAfter = messages.hasNextPage;

    _scheduleRefresh();
  }

  List<List<List<Message>>> _partitionMessages(Iterable<Message> messages) {
    const maxTimeDifference = 5;
    final List<List<List<Message>>> partitions = [];
    for (final (index, message) in messages.indexed) {
      final lastDatePartition = partitions.lastOrNull;
      final lastPartititon = lastDatePartition?.lastOrNull;
      final lastMessage = lastPartititon?.lastOrNull;

      final lastMessageAuthorId = lastMessage?.author?.bitrixId ?? -2;
      final messageAuthorId = message.author?.bitrixId;
      final timeDifference =
          lastMessage
              ?.dateTime //
              .difference(message.dateTime)
              .inMinutes
              .abs() ??
          maxTimeDifference;
      if (index == unreadMessagesCount) {
        _lastReadMessageId = index == 0 ? null : message.messageId;
      }
      if (!(lastMessage?.dateTime.isSameDate(message.dateTime) ?? false)) {
        partitions.add([
          [message],
        ]);
        continue;
      }
      if (lastMessageAuthorId == messageAuthorId &&
          timeDifference < maxTimeDifference &&
          message.messageStatus != MessageState.system &&
          index != unreadMessagesCount) {
        lastPartititon?.add(message);
        continue;
      }

      lastDatePartition?.add([message]);
    }
    _lastReadMessageId ??= -1;
    return partitions;
  }

  Future<void> _readMessages(
    int chatId,
    List<Message> messages, {
    required bool latest,
  }) async {
    if (DemoModeStatus.demoModeEnabled) {
      return;
    }
    // При опросе портал возвращает последние сообщения вместе с новыми.
    final ids = messages.map((message) => message.messageId).toSet();
    final pending = ids.difference(_lastReadBatch);
    if (pending.isEmpty) {
      return;
    }
    final success = await _messagesAggregator.readMessages(
      chatId: chatId,
      messageIds: pending,
    );
    if (latest && success) {
      _lastReadBatch = ids;
    }
  }

  FutureOr<bool> _sendMessageWrapper<T>(
    FutureOr<T?> Function() sendFunction,
  ) async =>
      await typedBusyCallAsync<bool>(() async {
        if (DemoModeStatus.demoModeEnabled) {
          return false;
        }
        if (_dialog == null) {
          return false;
        }
        if (chatId == null) {
          return false;
        }
        final result = await _onlineRequestService.executeAuthorized<T>(
          sendFunction,
        );

        await _pendingRefresh;
        await _refreshMessages();
        replyMessage = null;

        return result != null;
      }) ??
      false;
}
