// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:unn_mobile/core/misc/file_helpers/file_functions.dart';
import 'package:unn_mobile/core/misc/git/git_folder.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/announcement_environment_provider.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/announcement_image_cache_path.dart';
import 'package:unn_mobile/core/misc/requests/serial_task_queue.dart';
import 'package:unn_mobile/core/models/git/cached_git_resource.dart';
import 'package:unn_mobile/core/models/giveaway_promo/announcement_catalog.dart';
import 'package:unn_mobile/core/providers/interfaces/git/git_resource_cache_provider.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';

class AnnouncementCatalogCacheProvider
    implements GitResourceCacheProvider<AnnouncementCatalog> {
  final GitResourceCacheProvider<AnnouncementCatalog> _cache;
  final AnnouncementEnvironmentProvider _environmentProvider;
  final LoggerService _logger;
  final _queue = SerialTaskQueue();

  AnnouncementCatalogCacheProvider(
    this._cache,
    this._environmentProvider,
    this._logger,
  );

  @override
  Future<CachedGitResource<AnnouncementCatalog>?> getData() =>
      _queue.run(() async {
        final saved = await _cache.getData();
        if (saved == null) {
          return null;
        }
        final filtered = await _filter(saved);
        if (filtered.data.cacheScope != saved.data.cacheScope ||
            filtered.data.allItems.length != saved.data.allItems.length) {
          await _cache.saveData(filtered);
        }
        return filtered;
      });

  @override
  Future<void> saveData(CachedGitResource<AnnouncementCatalog>? data) =>
      _queue.run(() async {
        if (data == null) {
          return;
        }
        final filtered = await _filter(data);
        await _cache.saveData(filtered);
        try {
          await _removeUnusedImages(filtered.data.imagePaths);
        } catch (error, stack) {
          _logger.logError(error, stack);
        }
      });

  Future<CachedGitResource<AnnouncementCatalog>> _filter(
    CachedGitResource<AnnouncementCatalog> resource,
  ) async {
    final environment = await _environmentProvider.load();
    final scope = environment.cacheScope;
    return CachedGitResource(
      data: resource.data.relevantTo(
        environment,
        DateTime.now(),
        cacheScope: resource.data.cacheScope == scope ? scope : null,
      ),
      sha: resource.sha,
    );
  }

  Future<void> _removeUnusedImages(Set<String> imagePaths) async {
    final cachePath = await getDownloadPath();
    if (cachePath == null) {
      return;
    }
    final directory = Directory(
      p.join(cachePath, GitPath.announcements.directory),
    );
    if (!await directory.exists()) {
      return;
    }
    final keep = {
      for (final imagePath in imagePaths)
        if (resolveAnnouncementImageCachePath(imagePath) case final path?)
          p.join(cachePath, path.folder, path.name),
    };
    await for (final entity in directory.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is File && !keep.contains(entity.path)) {
        await entity.delete();
      }
    }
  }

  @override
  Future<bool> isContained() => _cache.isContained();

  @override
  Future<void> removeData() => _queue.run(_cache.removeData);
}
