// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/feed/rating_list.dart';
import 'package:unn_mobile/core/models/feed/reaction_user.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/services/interfaces/feed/reaction_rating_list_service.dart';
import 'package:unn_mobile/core/viewmodels/base_view_model.dart';

class _ReactionBucket {
  final Map<Object, UserShortInfo> users = {};
  int nextPage = 1;
  bool hasMore = true;
  bool hasLoadedAny = false;
  bool isLoading = false;
  bool hasError = false;
}

class FeedReactionsViewModel extends BaseViewModel {
  final ReactionRatingListService _service;
  final String voteKeySigned;

  final Map<ReactionType, int> _reactionCounts = {};
  final Map<ReactionType, _ReactionBucket> _buckets = {};

  ReactionType? _selectedReaction;
  bool _isInitializing = false;
  bool _countsLoaded = false;
  bool _hasCountsError = false;

  FeedReactionsViewModel(
    this._service,
    this.voteKeySigned, {
    Map<ReactionType, int>? initialCounts,
  }) {
    if (initialCounts != null) {
      _applyCounts(initialCounts);
    }
    _reconcileSelection();
  }

  bool get isInitializing => _isInitializing;
  bool get hasCountsError => _hasCountsError;
  ReactionType? get selectedReaction => _selectedReaction;

  int get totalCount =>
      _reactionCounts.values.fold(0, (sum, count) => sum + count);

  List<ReactionType> get activeReactions =>
      RatingList.sortedActiveReactions(_reactionCounts);

  List<ReactionType?> get filterTabs {
    final active = activeReactions;
    if (active.length <= 1) {
      return active;
    }
    return [null, ...active];
  }

  int get selectedTabIndex {
    final index = filterTabs.indexOf(_selectedReaction);
    return index < 0 ? 0 : index;
  }

  int countFor(ReactionType? reaction) =>
      reaction == null ? totalCount : (_reactionCounts[reaction] ?? 0);

  List<ReactionUser> usersFor(ReactionType? reaction) {
    if (reaction != null) {
      final bucket = _buckets[reaction];
      if (bucket == null) {
        return const [];
      }
      return [
        for (final user in bucket.users.values)
          ReactionUser(user: user, reaction: reaction),
      ];
    }

    return [
      for (final type in activeReactions)
        if (_buckets[type] case final bucket?)
          for (final user in bucket.users.values)
            ReactionUser(user: user, reaction: type),
    ];
  }

  bool isLoadingFor(ReactionType? reaction) {
    if (_isInitializing && usersFor(reaction).isEmpty) {
      return true;
    }
    if (reaction != null) {
      return _buckets[reaction]?.isLoading ?? false;
    }
    return activeReactions.any((type) => _buckets[type]?.isLoading ?? false);
  }

  bool hasMoreFor(ReactionType? reaction) {
    if (reaction != null) {
      return (_reactionCounts[reaction] ?? 0) > 0 &&
          (_buckets[reaction]?.hasMore ?? true);
    }
    return activeReactions.any((type) => _buckets[type]?.hasMore ?? true);
  }

  bool hasErrorFor(ReactionType? reaction) {
    if (_hasCountsError && usersFor(reaction).isEmpty) {
      return true;
    }
    if (reaction != null) {
      return _buckets[reaction]?.hasError ?? false;
    }
    return activeReactions.any((type) => _buckets[type]?.hasError ?? false);
  }

  Future<void> init() async {
    if (disposed || _isInitializing) {
      return;
    }
    _isInitializing = true;
    _hasCountsError = false;
    notifyListeners();

    final freshCounts = await _service.getNumbersOfReactions(
      voteKeySigned: voteKeySigned,
    );
    if (disposed) {
      return;
    }

    _isInitializing = false;
    if (freshCounts != null) {
      _countsLoaded = true;
      _applyCounts(freshCounts);
      _reconcileSelection();
      notifyListeners();
      if (filterTabs.isNotEmpty) {
        await loadNextPageFor(_selectedReaction);
      }
      return;
    }

    if (_reactionCounts.isEmpty) {
      _hasCountsError = true;
      notifyListeners();
      return;
    }

    notifyListeners();
    await loadNextPageFor(_selectedReaction);
  }

  Future<void> selectFilter(ReactionType? reaction) async {
    if (disposed ||
        _selectedReaction == reaction ||
        !filterTabs.contains(reaction)) {
      return;
    }
    _selectedReaction = reaction;
    notifyListeners();

    if (!_hasLoadedAnyFor(reaction) &&
        hasMoreFor(reaction) &&
        !isLoadingFor(reaction)) {
      await loadNextPageFor(reaction);
    }
  }

  Future<void> loadNextPageFor(ReactionType? reaction) async {
    if (disposed) {
      return;
    }
    if (reaction != null) {
      await _loadReactionPage(reaction);
      return;
    }

    final active = activeReactions;
    if (active.isEmpty) {
      return;
    }

    final unloaded = [
      for (final type in active)
        if (_shouldLoadInitialPage(type)) type,
    ];
    if (unloaded.isNotEmpty) {
      await Future.wait(unloaded.map(_loadReactionPage));
      return;
    }

    for (final type in active) {
      final bucket = _buckets.putIfAbsent(type, _ReactionBucket.new);
      if (bucket.hasMore && !bucket.isLoading && !bucket.hasError) {
        await _loadReactionPage(type);
        return;
      }
    }
  }

  Future<void> retry(ReactionType? reaction) async {
    if (disposed) {
      return;
    }
    if (!_countsLoaded && _hasCountsError) {
      await init();
      return;
    }

    if (reaction != null) {
      final bucket = _buckets[reaction];
      if (bucket != null) {
        bucket.hasError = false;
      }
      await loadNextPageFor(reaction);
      return;
    }

    for (final type in activeReactions) {
      final bucket = _buckets[type];
      if (bucket != null && bucket.hasError) {
        bucket.hasError = false;
      }
    }
    notifyListeners();
    await loadNextPageFor(null);
  }

  bool _hasLoadedAnyFor(ReactionType? reaction) {
    if (reaction != null) {
      return _buckets[reaction]?.hasLoadedAny ?? false;
    }
    final active = activeReactions;
    return active.isNotEmpty &&
        active.every((type) => _buckets[type]?.hasLoadedAny ?? false);
  }

  bool _shouldLoadInitialPage(ReactionType type) {
    final bucket = _buckets[type];
    if (bucket == null) {
      return true;
    }
    return !bucket.hasLoadedAny &&
        !bucket.isLoading &&
        bucket.hasMore &&
        !bucket.hasError;
  }

  Future<void> _loadReactionPage(ReactionType reaction) async {
    final bucket = _buckets.putIfAbsent(reaction, _ReactionBucket.new);
    if (disposed || bucket.isLoading || !bucket.hasMore) {
      return;
    }

    bucket
      ..isLoading = true
      ..hasError = false;
    notifyListeners();

    final page = await _service.getReactionListByReaction(
      voteKeySigned: voteKeySigned,
      reactionType: reaction,
      pageNumber: bucket.nextPage,
    );
    if (disposed) {
      return;
    }

    bucket.isLoading = false;
    if (page == null) {
      bucket.hasError = true;
      notifyListeners();
      return;
    }

    final pageUsers = page.getUsers(reaction) ?? const <UserShortInfo>{};
    final previousCount = bucket.users.length;
    for (final user in pageUsers) {
      final Object key = user.bitrixId ?? (user.fullname, user.photoSrc);
      bucket.users[key] = user;
    }
    bucket.hasLoadedAny = true;

    final expectedCount = _reactionCounts[reaction] ?? 0;
    bucket.hasMore =
        pageUsers.isNotEmpty &&
        bucket.users.length > previousCount &&
        (expectedCount == 0 || bucket.users.length < expectedCount);
    bucket.nextPage++;

    notifyListeners();
  }

  void _applyCounts(Map<ReactionType, int> counts) {
    _reactionCounts
      ..clear()
      ..addEntries(counts.entries.where((entry) => entry.value > 0));
    _buckets.removeWhere((type, _) => !_reactionCounts.containsKey(type));
    for (final entry in _buckets.entries) {
      final expectedCount = _reactionCounts[entry.key] ?? 0;
      if (entry.value.hasLoadedAny &&
          entry.value.users.length >= expectedCount) {
        entry.value.hasMore = false;
      }
    }
  }

  void _reconcileSelection() {
    final tabs = filterTabs;
    if (tabs.isEmpty) {
      _selectedReaction = null;
      return;
    }
    if (!tabs.contains(_selectedReaction)) {
      _selectedReaction = tabs.first;
    }
  }
}
