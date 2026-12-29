// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:async';

import 'package:unn_mobile/core/misc/objects_with_pagination.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/dialog/dialog.dart';
import 'package:unn_mobile/core/models/dialog/dialog_query_parameter.dart';
import 'package:unn_mobile/core/models/dialog/preview_dialog.dart';
import 'package:unn_mobile/core/services/interfaces/common/online_request_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_service.dart';
import 'package:unn_mobile/core/viewmodels/base_view_model.dart';

class ChatScreenViewModel extends BaseViewModel {
  static const dialogLimit = 30;
  static const maxRetryAttempts = 5;

  final DialogService _dialogService;

  final CurrentUserSyncStorage _currentUserSyncStorage;

  final DialogSearchService _searchService;

  final OnlineRequestService _onlineRequestService;

  final List<Dialog> _dialogs = [];

  Future<void>? _loading;

  int? _currentUserId;

  bool _hasError = false;

  bool _hasMoreDialogs = false;

  ChatScreenViewModel(
    this._dialogService,
    this._currentUserSyncStorage,
    this._searchService,
    this._onlineRequestService,
  );

  int? get currentUserId => _currentUserId;

  Iterable<Dialog> get dialogs => _dialogs;

  bool get hasError => _hasError;

  bool get hasMoreDialogs => _hasMoreDialogs;

  Dialog? findDialog(int chatId) =>
      _dialogs.where((dialog) => dialog.chatId == chatId).firstOrNull;

  Future<void> ensureLoaded() => _dialogs.isEmpty ? init() : Future.value();

  Future<void> init() =>
      _loading ??= Future<void>.sync(() => busyCallAsync(() => _init(0)))
          .whenComplete(() => _loading = null);

  /// Обновляет начало списка, сохраняя загруженные страницы и прокрутку.
  Future<void> refreshPreviews() async {
    if (disposed || isBusy) {
      return;
    }
    final result = await _getDialogItems(limit: dialogLimit);
    if (result == null || disposed || isBusy) {
      return;
    }
    final ids = result.items.map((item) => item.chatId).toSet();
    if (result.hasMore) {
      _dialogs.removeWhere((item) => ids.contains(item.chatId));
    } else {
      _dialogs.clear();
    }
    _dialogs.insertAll(0, result.items);
    _hasMoreDialogs =
        result.hasMore && (_hasMoreDialogs || _dialogs.length <= dialogLimit);
    notifyListeners();
  }

  FutureOr<void> loadMore() => busyCallAsync(() async {
    _hasError = false;
    final dialogItems = await _getDialogItems(
      limit: dialogLimit,
      lastMessageDate: _dialogs.last.previewMessage.dateTime,
    );
    if (dialogItems == null) {
      return;
    }
    _dialogs.addAll(dialogItems.items);
    _hasMoreDialogs = dialogItems.hasMore;
  });

  Future<PartialResult<Dialog>?> _getDialogItems({
    required int limit,
    DateTime? lastMessageDate,
  }) => _onlineRequestService.executeAuthorized<PartialResult<Dialog>>(
    () => _dialogService.getDialogs(
      dialogQueryParameter: DialogQueryParameter(
        limit: limit,
        lastMessageDate: lastMessageDate,
      ),
    ),
  );

  FutureOr<void> _init(int failedAttempts) async {
    if (failedAttempts == maxRetryAttempts) {
      _hasError = true;
      return;
    }
    _hasError = false;
    final dialogItems = await _getDialogItems(limit: dialogLimit);
    if (dialogItems == null) {
      await _init(failedAttempts + 1);
      return;
    }
    _hasMoreDialogs = dialogItems.hasMore;
    _dialogs
      ..clear()
      ..addAll(dialogItems.items);

    _currentUserId = _currentUserSyncStorage.currentUserData?.bitrixId;
  }

  Future<Iterable<PreviewDialog>> getSuggestions(String query) async {
    if (query.length < 3) {
      final history = await _searchService.getHistory();
      return history?.where((e) => e.title.contains(query)) ?? [];
    }
    return await _searchService.search(query) ?? [];
  }
}
