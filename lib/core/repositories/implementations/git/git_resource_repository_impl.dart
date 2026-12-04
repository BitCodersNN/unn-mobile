// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/misc/git/git_folder.dart';
import 'package:unn_mobile/core/models/git/cached_git_resource.dart';
import 'package:unn_mobile/core/providers/interfaces/git/git_resource_cache_provider.dart';
import 'package:unn_mobile/core/repositories/interfaces/git/git_resource_repository.dart';
import 'package:unn_mobile/core/services/interfaces/common/last_commit_sha_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/git/git_resource_source.dart';

class GitResourceRepositoryImpl<T> implements GitResourceRepository<T> {
  final GitResourceCacheProvider<T> _cache;
  final GitResourceSource<T> _source;
  final LastCommitShaService _shaService;
  final LoggerService _logger;
  final bool Function(Object?) _needsRefresh;
  final Future<void>? Function(CachedGitResource<Object?>) _onCacheUpdated;
  Future<CachedGitResource<T>?>? _refreshing;

  GitResourceRepositoryImpl(
    this._cache,
    this._source,
    this._shaService,
    this._logger, {
    bool Function(T)? needsRefresh,
    Future<void> Function(CachedGitResource<T>)? onCacheUpdated,
  }) : _needsRefresh = ((data) => needsRefresh?.call(data as T) ?? false),
       _onCacheUpdated = ((resource) =>
           onCacheUpdated?.call(resource as CachedGitResource<T>));

  @override
  Future<CachedGitResource<T>?> get() async {
    final refreshing = _refreshing;
    return await _cache.readCachedResource() ?? await (refreshing ?? refresh());
  }

  @override
  Future<CachedGitResource<T>?> getCached() => _cache.readCachedResource();

  @override
  Future<CachedGitResource<T>?> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<CachedGitResource<T>?> _refresh() async {
    CachedGitResource<T>? cached;
    try {
      cached = await _cache.readCachedResource();
    } catch (error, stack) {
      _logger.logError(error, stack);
    }
    try {
      return await _loadUpdate(cached);
    } catch (error, stack) {
      _logger.logError(error, stack);
      return cached;
    }
  }

  Future<CachedGitResource<T>?> _loadUpdate(
    CachedGitResource<T>? cached,
  ) async {
    final sha = await _shaService.getSha(gitPath: _source.path);
    if (cached != null &&
        (sha == null || (sha == cached.sha && !_needsRefresh(cached.data)))) {
      return cached;
    }
    final data = await _source.load(revision: sha ?? GitPath.branch);
    if (data == null) {
      return cached;
    }
    final updated = CachedGitResource(data: data, sha: sha);
    await _cache.saveCachedResource(updated);
    try {
      await _onCacheUpdated(updated);
    } catch (error, stack) {
      _logger.logError(error, stack);
    }
    return updated;
  }
}
