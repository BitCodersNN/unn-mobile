// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/foundation.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/viewmodels/base_view_model.dart';

abstract class PaginatedUserListViewModel<T extends UserShortInfo>
    extends BaseViewModel {
  final Map<Object, T> _items = {};
  int? _totalCount;
  int _nextPage = 1;
  bool _hasMore = true;
  bool _hasError = false;

  PaginatedUserListViewModel({this._totalCount});

  List<T> get items => List.unmodifiable(_items.values);
  int? get totalCount => _totalCount;
  bool get hasMore => _hasMore;
  bool get hasError => _hasError;

  Future<void> loadNextPage() async {
    if (disposed || isBusy || !_hasMore) {
      return;
    }
    await busyCallAsync(_loadPage);
  }

  @protected
  Future<List<T>?> fetchPage(int pageNumber);

  @protected
  Object itemKey(UserShortInfo item) =>
      item.bitrixId ?? (item.fullname, item.photoSrc);

  @protected
  bool shouldReplace(UserShortInfo existing, UserShortInfo incoming) => false;

  @protected
  void updateTotalCount(int? value) {
    _totalCount = value;
  }

  Future<void> _loadPage() async {
    _hasError = false;
    final page = await fetchPage(_nextPage);
    if (disposed) {
      return;
    }
    _hasError = page == null;
    if (page == null) {
      return;
    }
    final previousCount = _items.length;
    for (final item in page) {
      final key = itemKey(item);
      final previous = _items[key];
      if (previous == null || shouldReplace(previous, item)) {
        _items[key] = item;
      }
    }
    _hasMore =
        page.isNotEmpty &&
        _items.length > previousCount &&
        (_totalCount == null || _items.length < _totalCount!);
    _nextPage++;
  }
}
