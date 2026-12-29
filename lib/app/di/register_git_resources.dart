// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/github_raw_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/host_type.dart';
import 'package:unn_mobile/core/constants/string_keys/git_resource_cache_keys.dart';
import 'package:unn_mobile/core/misc/birthday/birthday_greeting_manager.dart';
import 'package:unn_mobile/core/misc/git/git_folder.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/announcement_environment_provider.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/giveaway_promo_manager.dart';
import 'package:unn_mobile/core/misc/json/json_utils.dart';
import 'package:unn_mobile/core/misc/loading_page/loading_page_logo_cache.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/about/authors_catalog.dart';
import 'package:unn_mobile/core/models/birthday/birthday_greeting_catalog.dart';
import 'package:unn_mobile/core/models/git/cached_git_resource.dart';
import 'package:unn_mobile/core/models/giveaway_promo/announcement_catalog.dart';
import 'package:unn_mobile/core/models/loading_page/loading_page_catalog.dart';
import 'package:unn_mobile/core/providers/implementations/birthday/birthday_greeting_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/git/git_resource_cache_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/giveaway_promo/announcement_catalog_cache_provider.dart';
import 'package:unn_mobile/core/providers/implementations/giveaway_promo/giveaway_promo_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/birthday/birthday_greeting_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/git/git_resource_cache_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/giveaway_promo/giveaway_promo_provider.dart';
import 'package:unn_mobile/core/repositories/implementations/git/git_resource_repository_impl.dart';
import 'package:unn_mobile/core/repositories/interfaces/git/git_resource_repository.dart';
import 'package:unn_mobile/core/services/implementations/common/last_commit_sha_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/git/git_config_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/git/git_json_resource_source.dart';
import 'package:unn_mobile/core/services/implementations/giveaway_promo/announcement_image_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/giveaway_promo/announcement_resource_source.dart';
import 'package:unn_mobile/core/services/implementations/loading_page/loading_page_resource_source.dart';
import 'package:unn_mobile/core/services/implementations/loading_page/logo_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/common/last_commit_sha_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/git/git_config_service.dart';
import 'package:unn_mobile/core/services/interfaces/git/git_resource_source.dart';
import 'package:unn_mobile/core/services/interfaces/giveaway_promo/announcement_image_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/loading_page/logo_downloader_service.dart';

void registerGitResources(
  Injector injector,
  ApiHelper Function(HostType) getApiHelper,
) {
  final get = injector.get;

  void registerGitResource<T>(
    GitPath path,
    T Function(Object? json) fromJson, {
    required String cacheKey,
    required JsonMap Function(T data) toJson,
    GitResourceSource<T>? source,
    bool Function(T)? needsRefresh,
    Future<void> Function(CachedGitResource<T>)? onCacheUpdated,
  }) {
    injector.registerSingleton<GitResourceRepository<T>>(
      () => GitResourceRepositoryImpl(
        GitResourceCacheProviderImpl(
          get<StorageService>(),
          get<LoggerService>(),
          fromJson,
          key: cacheKey,
          toJson: toJson,
        ),
        source ??
            GitJsonResourceSource(
              get<GitConfigService>(),
              fromJson,
              path: path,
            ),
        get<LastCommitShaService>(),
        get<LoggerService>(),
        needsRefresh: needsRefresh,
        onCacheUpdated: onCacheUpdated,
      ),
    );
  }

  injector
    ..registerSingleton<BirthdayGreetingMetaProvider>(
      () => BirthdayGreetingMetaProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<BirthdayGreetingManager>(
      () => BirthdayGreetingManager(
        get<BirthdayGreetingMetaProvider>(),
        get<LoggerService>(),
        get<GitResourceRepository<BirthdayGreetingCatalog>>(),
      ),
    )
    ..registerSingleton<GiveawayPromoProvider>(
      () => GiveawayPromoProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<AnnouncementEnvironmentProvider>(
      () => AnnouncementEnvironmentProvider(get<CurrentUserSyncStorage>()),
    )
    ..registerSingleton<GiveawayPromoManager>(
      () => GiveawayPromoManager(
        get<GiveawayPromoProvider>(),
        get<LoggerService>(),
        get<GitResourceRepository<AnnouncementCatalog>>(),
        get<AnnouncementImageDownloaderService>(),
        get<CurrentUserSyncStorage>(),
        environmentProvider: get<AnnouncementEnvironmentProvider>(),
      ),
    )
    ..registerSingleton<GitConfigService>(
      () => GitConfigServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.githubRaw),
      ),
    )
    ..registerSingleton<LastCommitShaService>(
      () => LastCommitShaServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.github),
      ),
    )
    ..registerSingleton<LogoDownloaderService>(
      () => LogoDownloaderServiceImpl(
        get<LoggerService>(),
        get<GitHubRawApiHelper>(),
      ),
    )
    ..registerSingleton<AnnouncementImageDownloaderService>(
      () => AnnouncementImageDownloaderServiceImpl(
        get<LoggerService>(),
        get<GitHubRawApiHelper>(),
      ),
    );

  registerGitResource<LoadingPageCatalog>(
    GitPath.loadingScreen,
    LoadingPageCatalog.fromJson,
    cacheKey: GitResourceCacheKeys.loadingPages,
    toJson: (catalog) => catalog.toJson(),
    needsRefresh: (catalog) => !catalog.isCurrentFormat,
    onCacheUpdated: pruneLoadingPageLogoCache,
    source: LoadingPageResourceSource(
      get<GitConfigService>(),
      get<LogoDownloaderService>(),
    ),
  );
  registerGitResource<AuthorsCatalog>(
    GitPath.authors,
    AuthorsCatalog.fromJson,
    cacheKey: GitResourceCacheKeys.authors,
    toJson: (catalog) => catalog.toJson(),
  );
  registerGitResource<BirthdayGreetingCatalog>(
    GitPath.birthday,
    BirthdayGreetingCatalog.fromJson,
    cacheKey: GitResourceCacheKeys.birthday,
    toJson: (catalog) => catalog.toJson(),
  );
  injector
    ..registerSingleton<GitResourceCacheProviderImpl<AnnouncementCatalog>>(
      () => GitResourceCacheProviderImpl(
        get<StorageService>(),
        get<LoggerService>(),
        AnnouncementCatalog.fromJson,
        key: GitResourceCacheKeys.announcements,
        toJson: (catalog) => catalog.toJson(),
      ),
    )
    ..registerSingleton<GitResourceCacheProvider<AnnouncementCatalog>>(
      () => AnnouncementCatalogCacheProvider(
        get<GitResourceCacheProviderImpl<AnnouncementCatalog>>(),
        get<AnnouncementEnvironmentProvider>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<GitResourceSource<AnnouncementCatalog>>(
      () => AnnouncementResourceSource(
        get<GitConfigService>(),
        get<AnnouncementImageDownloaderService>(),
        get<AnnouncementEnvironmentProvider>(),
      ),
    )
    ..registerSingleton<GitResourceRepository<AnnouncementCatalog>>(
      () => GitResourceRepositoryImpl(
        get<GitResourceCacheProvider<AnnouncementCatalog>>(),
        get<GitResourceSource<AnnouncementCatalog>>(),
        get<LastCommitShaService>(),
        get<LoggerService>(),
        needsRefresh: (catalog) => catalog.cacheScope == null,
      ),
    );
}
