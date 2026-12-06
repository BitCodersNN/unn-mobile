// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:unn_mobile/core/viewmodels/base_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/main_page_route_view_model.dart';
import 'package:unn_mobile/features/people/domain/people_search_repository.dart';
import 'package:unn_mobile/features/people/domain/people_search_result.dart';
import 'package:unn_mobile/features/people/domain/person_preview.dart';
import 'package:unn_mobile/features/people/domain/person_search_mode.dart';

class PeopleSearchPage {
  List<PersonPreview> _people = const [];
  int _offset = 0;
  int? _total;
  bool _loaded = false;
  bool _searching = false;
  bool _loadingMore = false;
  bool _hasError = false;
  bool _hasMoreError = false;
  bool _hasMore = false;

  List<PersonPreview> get people => _people;
  int? get total => _total;
  bool get hasLoaded => _loaded;
  bool get isSearching => _searching;
  bool get isLoadingMore => _loadingMore;
  bool get hasError => _hasError;
  bool get hasMoreError => _hasMoreError;
  bool get hasMore => _hasMore;
}

class PeopleScreenViewModel extends BaseViewModel
    implements MainPageRouteViewModel {
  static const int _pageSize = 20;
  static const Duration _searchDelay = Duration(milliseconds: 350);

  final PeopleSearchRepository _repository;
  final Map<PersonSearchMode, PeopleSearchPage> _pages = {
    for (final mode in PersonSearchMode.values) mode: PeopleSearchPage(),
  };
  Timer? _debounce;
  PersonSearchMode? _debouncedMode;
  String _query = '';
  PersonSearchMode _mode = PersonSearchMode.students;

  PeopleScreenViewModel(this._repository);

  String get query => _query;
  PersonSearchMode get mode => _mode;
  PeopleSearchPage pageFor(PersonSearchMode mode) => _pages[mode]!;

  void updateQuery(String value) {
    final query = value.trim();
    if (query == _query) {
      return;
    }
    _cancelDebounce();
    _query = query;
    for (final mode in PersonSearchMode.values) {
      _pages[mode] = PeopleSearchPage();
    }
    _startSearch(_mode, delayed: true);
  }

  void selectMode(PersonSearchMode mode) {
    if (mode == _mode) {
      return;
    }
    _cancelDebounce();
    _mode = mode;
    final page = pageFor(mode);
    if (!page.hasLoaded && !page.isSearching) {
      _startSearch(mode);
    } else {
      notifyListeners();
    }
  }

  void submit({PersonSearchMode? mode}) {
    final selectedMode = mode ?? _mode;
    if (pageFor(selectedMode).isSearching && _debouncedMode != selectedMode) {
      return;
    }
    _cancelDebounce();
    _startSearch(selectedMode);
  }

  @override
  void refresh() => submit();

  void _cancelDebounce() {
    _debounce?.cancel();
    if (_debouncedMode case final mode?) {
      pageFor(mode)._searching = false;
    }
    _debounce = null;
    _debouncedMode = null;
  }

  void _startSearch(PersonSearchMode mode, {bool delayed = false}) {
    final page = PeopleSearchPage().._searching = _query.isNotEmpty;
    _pages[mode] = page;
    notifyListeners();
    if (!page.isSearching) {
      return;
    }
    final query = _query;
    if (delayed) {
      _debouncedMode = mode;
      _debounce = Timer(_searchDelay, () {
        _debouncedMode = null;
        _debounce = null;
        unawaited(_loadFirst(mode, page, query));
      });
    } else {
      unawaited(_loadFirst(mode, page, query));
    }
  }

  bool _isCurrent(PersonSearchMode mode, PeopleSearchPage page) =>
      !disposed && identical(_pages[mode], page);

  Future<void> _loadFirst(
    PersonSearchMode mode,
    PeopleSearchPage page,
    String query,
  ) => _fetchPage(
    mode: mode,
    page: page,
    query: query,
    offset: 0,
    onCompleted: ({required hasError}) {
      page
        .._searching = false
        .._loaded = true
        .._hasError = hasError;
    },
  );

  Future<void> loadMore({PersonSearchMode? mode}) async {
    final selectedMode = mode ?? _mode;
    final page = pageFor(selectedMode);
    if (!page.hasMore || page.isSearching || page.isLoadingMore || disposed) {
      return;
    }
    page
      .._loadingMore = true
      .._hasMoreError = false;
    notifyListeners();
    await _fetchPage(
      mode: selectedMode,
      page: page,
      query: _query,
      offset: page._offset,
      onCompleted: ({required hasError}) {
        page
          .._loadingMore = false
          .._hasMoreError = hasError;
      },
    );
  }

  Future<void> _fetchPage({
    required PersonSearchMode mode,
    required PeopleSearchPage page,
    required String query,
    required int offset,
    required void Function({required bool hasError}) onCompleted,
  }) async {
    final result = await _repository.search(
      mode: mode,
      query: query,
      offset: offset,
      count: _pageSize,
    );
    if (!_isCurrent(mode, page)) {
      return;
    }
    onCompleted(hasError: result == null);
    if (result != null) {
      _appendPage(page, result);
    }
    notifyListeners();
  }

  void _appendPage(PeopleSearchPage page, PeopleSearchResult result) {
    final known = page.people.map((person) => person.userId).toSet();
    page._people = List.unmodifiable([
      ...page.people,
      ...result.items.where((person) => known.add(person.userId)),
    ]);
    page
      .._offset += result.items.length
      .._total = result.total
      .._hasMore = result.items.isNotEmpty && page._offset < result.total;
  }

  @override
  void dispose() {
    _cancelDebounce();
    super.dispose();
  }
}
