// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:convert';

import 'package:unn_mobile/core/misc/json/json_utils.dart';
import 'package:unn_mobile/core/models/git/cached_git_resource.dart';
import 'package:unn_mobile/core/providers/interfaces/git/git_resource_cache_provider.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';

class _GitResourceCacheKeys {
  static const String data = 'data';
  static const String sha = 'sha';
}

class GitResourceCacheProviderImpl<T> implements GitResourceCacheProvider<T> {
  final StorageService _storage;
  final LoggerService _logger;
  final T Function(Object? json) _fromJson;
  final JsonMap Function(Object? data) _toJson;
  final String key;

  GitResourceCacheProviderImpl(
    this._storage,
    this._logger,
    this._fromJson, {
    required this.key,
    required JsonMap Function(T data) toJson,
  }) : _toJson = ((data) => toJson(data as T));

  @override
  Future<CachedGitResource<T>?> readCachedResource() async {
    try {
      return await _read();
    } catch (error, stack) {
      _logger.logError(error, stack);
      return null;
    }
  }

  Future<CachedGitResource<T>?> _read() async {
    final saved = await _storage.read(key: key);
    if (saved == null) {
      return null;
    }
    final json = jsonDecode(saved);
    if (json is! JsonMap || !json.containsKey(_GitResourceCacheKeys.data)) {
      return null;
    }
    return CachedGitResource(
      data: _fromJson(json[_GitResourceCacheKeys.data]),
      sha: json[_GitResourceCacheKeys.sha] as String?,
    );
  }

  @override
  Future<void> saveCachedResource(CachedGitResource<T>? resource) async {
    if (resource == null) {
      return;
    }
    await _storage.write(
      key: key,
      value: jsonEncode({
        _GitResourceCacheKeys.data: _toJson(resource.data),
        _GitResourceCacheKeys.sha: resource.sha,
      }),
    );
  }
}
