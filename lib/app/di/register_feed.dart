// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/host_type.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/feed/blog_post_type.dart';
import 'package:unn_mobile/core/providers/implementations/feed/blog_post_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/feed/last_feed_load_date_time_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/feed/blog_post_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/feed/last_feed_load_date_time_provider.dart';
import 'package:unn_mobile/core/services/implementations/feed/blog_post_comments_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/blog_post_receivers/blog_post_detail_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/blog_post_receivers/blog_post_pagination_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/blog_post_receivers/refresh_blog_post_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/blog_post_search_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/blog_post_viewers_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/featured_blog_post_action/important_blog_post_acknowledgement_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/featured_blog_post_action/important_blog_post_users_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/featured_blog_post_action/pinning_blog_post_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/feed_file_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_comments_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_receivers/blog_post_detail_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_receivers/blog_post_pagination_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_receivers/refresh_blog_post_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_viewers_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/featured_blog_post_action/important_blog_post_acknowledgement_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/featured_blog_post_action/important_blog_post_users_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/featured_blog_post_action/pinning_blog_post_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/feed_file_downloader_service.dart';

void registerFeed(
  Injector injector,
  ApiHelper Function(HostType) getApiHelper,
) {
  final get = injector.get;

  injector
    ..registerSingleton<FeedFileDownloaderService>(
      () => FeedFileDownloaderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<LastFeedLoadDateTimeProvider>(
      () => LastFeedLoadDateTimeProviderImpl(get<StorageService>()),
    )
    ..registerDependency<PinningBlogPostService>(
      () => PinningBlogPostServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<BlogPostCommentsService>(
      () => BlogPostCommentsServiceImpl(
        get<LoggerService>(),
        get<CurrentUserSyncStorage>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerDependency<ImportantBlogPostAcknowledgementService>(
      () => ImportantBlogPostAcknowledgementServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerDependency<BlogPostViewersService>(
      () => BlogPostViewersServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerDependency<ImportantBlogPostUsersService>(
      () => ImportantBlogPostUsersServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<RefreshBlogPostService>(
      () => RefreshBlogPostServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
        get<CurrentUserSyncStorage>(),
      ),
    )
    ..registerSingleton<BlogPostDetailService>(
      () => BlogPostDetailServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
        get<CurrentUserSyncStorage>(),
      ),
    )
    ..registerSingleton<BlogPostSearchService>(
      () => BlogPostSearchServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<BlogPostPaginationService>(
      () => BlogPostPaginationServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
        get<CurrentUserSyncStorage>(),
      ),
    );

  for (final type in BlogPostType.values) {
    injector.registerDependency<BlogPostProvider>(
      () => BlogPostProviderImpl(
        get<StorageService>(),
        get<LoggerService>(),
        type,
      ),
      dependencyName: type.stringValue,
    );
  }
}
