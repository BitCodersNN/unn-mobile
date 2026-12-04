// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/foundation.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/core/aggregators/implementations/message_reaction_service_aggregator_impl.dart';
import 'package:unn_mobile/core/aggregators/implementations/message_service_aggregator_impl.dart';
import 'package:unn_mobile/core/aggregators/interfaces/message_reaction_service_aggregator.dart';
import 'package:unn_mobile/core/aggregators/interfaces/message_service_aggregator.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/github_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/github_raw_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/host_type.dart';
import 'package:unn_mobile/core/api_helpers/implementations/rasp_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/unn_mobile_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/unn_portal_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/unn_source_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/web_unn_mobile_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/web_unn_portal_api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/web_unn_source_api_helper.dart';
import 'package:unn_mobile/core/constants/string_keys/git_resource_cache_keys.dart';
import 'package:unn_mobile/core/misc/app_open_tracker.dart';
import 'package:unn_mobile/core/misc/app_settings.dart';
import 'package:unn_mobile/core/misc/birthday/birthday_greeting_manager.dart';
import 'package:unn_mobile/core/misc/git/git_folder.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/announcement_environment_provider.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/giveaway_promo_manager.dart';
import 'package:unn_mobile/core/misc/json/json_utils.dart';
import 'package:unn_mobile/core/misc/loading_page/loading_page_logo_cache.dart';
import 'package:unn_mobile/core/misc/schedule_activity/schedule_activity_platform.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/about/authors_catalog.dart';
import 'package:unn_mobile/core/models/birthday/birthday_greeting_catalog.dart';
import 'package:unn_mobile/core/models/common/online_status_data.dart';
import 'package:unn_mobile/core/models/feed/blog_post_type.dart';
import 'package:unn_mobile/core/models/git/cached_git_resource.dart';
import 'package:unn_mobile/core/models/giveaway_promo/announcement_catalog.dart';
import 'package:unn_mobile/core/models/loading_page/loading_page_catalog.dart';
import 'package:unn_mobile/core/providers/implementations/authorisation/authorisation_data_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/birthday/birthday_greeting_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/common/app_theme_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/common/message_ignored_keys_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/feed/blog_post_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/feed/last_feed_load_date_time_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/git/git_resource_cache_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/giveaway_promo/announcement_catalog_cache_provider.dart';
import 'package:unn_mobile/core/providers/implementations/giveaway_promo/giveaway_promo_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/grade_book/mark_by_subject_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/main_page/menu_order_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/profile/user_data_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/schedule/offline_schedule_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/schedule_activity/schedule_activity_settings_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/authorisation/auth_data_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/birthday/birthday_greeting_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/common/app_theme_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/common/message_ignored_keys_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/feed/blog_post_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/feed/last_feed_load_date_time_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/git/git_resource_cache_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/giveaway_promo/giveaway_promo_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/grade_book/mark_by_subject_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/main_page/menu_order_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/profile/user_data_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/schedule/offline_schedule_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/schedule_activity/schedule_activity_settings_provider.dart';
import 'package:unn_mobile/core/repositories/implementations/git/git_resource_repository_impl.dart';
import 'package:unn_mobile/core/repositories/interfaces/git/git_resource_repository.dart';
import 'package:unn_mobile/core/services/implementations/authentication/source_auth_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/authentication/stream_auth_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/authentication/unn_auth_refresh_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/authentication/unn_auth_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/certificate/certificate_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/certificate/certificate_path_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/certificate/certificate_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/app_theme_controller_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/console_logger_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/file_data_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/firebase_logger_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/last_commit_sha_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/message_ignore_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/online_request_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/palette_link_platform_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/search_id_on_portal_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/storage_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/dialog_search_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/dialog_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_fetcher_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_file_sender_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_reader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_remover_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_sender_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_updater_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/reaction/message_reaction_fetcher_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/reaction/message_reaction_mutator_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/distance_course_semester_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/distance_course_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/distance_learning_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/session_checker_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/webinar_service_impl.dart';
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
import 'package:unn_mobile/core/services/implementations/feed/reaction_action_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/reaction_rating_list_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/git/git_config_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/git/git_json_resource_source.dart';
import 'package:unn_mobile/core/services/implementations/giveaway_promo/announcement_image_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/giveaway_promo/announcement_resource_source.dart';
import 'package:unn_mobile/core/services/implementations/grade_book/curriculum_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/grade_book/grade_book_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/loading_page/loading_page_resource_source.dart';
import 'package:unn_mobile/core/services/implementations/loading_page/logo_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/lecturer_profile_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/profile_of_current_user_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/profile_search_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/profile_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule/export_schedule_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule/offline_schedule_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule/schedule_search_history_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule/schedule_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule_widget/schedule_widget_platform_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule_widget/schedule_widget_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/authorisation_refresh_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/source_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/stream_auth_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/unn_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificate_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificate_path_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificates_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/app_theme_controller.dart';
import 'package:unn_mobile/core/services/interfaces/common/file_data_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/last_commit_sha_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/message_ignore_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/online_request_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/palette_link_platform.dart';
import 'package:unn_mobile/core/services/interfaces/common/search_id_on_portal_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_fetcher_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_file_sender_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_reader_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_remover_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_sender_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_updater_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/reaction/message_reaction_fetcher_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/reaction/message_reaction_mutator_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_semester_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_learning_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/session_checker_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/webinar_service.dart';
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
import 'package:unn_mobile/core/services/interfaces/feed/reaction_action_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/reaction_rating_list_service.dart';
import 'package:unn_mobile/core/services/interfaces/git/git_config_service.dart';
import 'package:unn_mobile/core/services/interfaces/git/git_resource_source.dart';
import 'package:unn_mobile/core/services/interfaces/giveaway_promo/announcement_image_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/grade_book/curriculum_service.dart';
import 'package:unn_mobile/core/services/interfaces/grade_book/grade_book_service.dart';
import 'package:unn_mobile/core/services/interfaces/loading_page/logo_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/lecturer_profile_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/profile_of_current_user_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/profile_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/profile_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/export_schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/offline_schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/schedule_search_history_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule_widget/schedule_widget_platform.dart';
import 'package:unn_mobile/core/services/interfaces/schedule_widget/schedule_widget_service.dart';
import 'package:unn_mobile/core/viewmodels/auth_page/auth_page_view_model.dart';
import 'package:unn_mobile/core/viewmodels/base_view_model.dart';
import 'package:unn_mobile/core/viewmodels/factories/attached_file_view_model_factory.dart';
import 'package:unn_mobile/core/viewmodels/factories/feed_comment_view_model_factory.dart';
import 'package:unn_mobile/core/viewmodels/factories/feed_post_view_model_factory.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/core/viewmodels/factories/message_reaction_view_model_factory.dart';
import 'package:unn_mobile/core/viewmodels/factories/profile_view_model_factory.dart';
import 'package:unn_mobile/core/viewmodels/factories/reaction_view_model_factory.dart';
import 'package:unn_mobile/core/viewmodels/loading_page/loading_page_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/about/about_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/certificates_online/certificate_item_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/certificates_online/certificates_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/chat/chat_inside_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/chat/chat_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/donations/donations_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/feed_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/grades/grades_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/schedule/schedule_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/settings/settings_screen_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/source/source_page_view_model.dart';
import 'package:unn_mobile/features/people/data/people_search_repository_impl.dart';
import 'package:unn_mobile/features/people/domain/people_search_repository.dart';
import 'package:unn_mobile/features/people/presentation/people_screen_view_model.dart';
import 'package:unn_mobile/ui/unn_mobile_colors.dart';

void registerDependencies() {
  final injector = Injector.appInstance;

  T get<T>({String dependencyName = ''}) =>
      injector.get<T>(dependencyName: dependencyName);

  ApiHelper getPlatformSpecificHelper<
    TWeb extends ApiHelper,
    TDefault extends ApiHelper
  >() => kIsWeb ? get<TWeb>() : get<TDefault>();

  final apiHelperFactories = {
    HostType.github: () => get<GithubApiHelper>(),
    HostType.githubRaw: () => get<GitHubRawApiHelper>(),
    HostType.unnMobile: () =>
        getPlatformSpecificHelper<WebUnnMobileApiHelper, UnnMobileApiHelper>(),
    HostType.unnPortal: () =>
        getPlatformSpecificHelper<WebUnnPortalApiHelper, UnnPortalApiHelper>(),
    HostType.unnSource: () =>
        getPlatformSpecificHelper<WebUnnSourceApiHelper, UnnSourceApiHelper>(),
    HostType.unnRasp: () => get<RaspApiHelper>(),
  };

  ApiHelper getApiHelper(HostType hostType) => apiHelperFactories[hostType]!();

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
    // =========================================================================
    // 1. БАЗОВАЯ ИНФРАСТРУКТУРА И УТИЛИТЫ
    // =========================================================================
    ..registerSingleton<LoggerService>(() {
      if (AppSettings.analyticsEnabled) {
        return FirebaseLoggerServiceImpl();
      }
      return ConsoleLoggerServiceImpl();
    })
    ..registerSingleton<MenuOrderProvider>(
      () => MenuOrderProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<OnlineStatusData>(OnlineStatusData.new)
    ..registerSingleton<StorageService>(StorageServiceImpl.new)
    ..registerSingleton<AppThemeProvider>(
      () => AppThemeProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<AppThemeController>(
      () => AppThemeControllerImpl(get<AppThemeProvider>()),
    )
    ..registerSingleton<PaletteLinkPlatform>(
      () => PaletteLinkPlatformImpl(get<LoggerService>()),
    )
    ..registerSingleton<AppOpenTracker>(
      () => AppOpenTracker(get<StorageService>()),
    )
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
    // =========================================================================
    // 2. СЕТЕВЫЕ ПОМОЩНИКИ (API HELPERS)
    // =========================================================================
    ..registerSingleton<GithubApiHelper>(GithubApiHelper.new)
    ..registerSingleton<GitHubRawApiHelper>(GitHubRawApiHelper.new)
    ..registerSingleton<RaspApiHelper>(RaspApiHelper.new)
    ..registerSingleton<UnnPortalApiHelper>(
      () => UnnPortalApiHelper(authorizationService: get<UnnAuthService>()),
    )
    ..registerSingleton<UnnMobileApiHelper>(
      () => UnnMobileApiHelper(authorizationService: get<UnnAuthService>()),
    )
    ..registerSingleton<WebUnnPortalApiHelper>(
      () => WebUnnPortalApiHelper(authorizationService: get<UnnAuthService>()),
    )
    ..registerSingleton<WebUnnMobileApiHelper>(
      () => WebUnnMobileApiHelper(authorizationService: get<UnnAuthService>()),
    )
    ..registerSingleton<UnnSourceApiHelper>(
      () => UnnSourceApiHelper(authorizationService: get<SourceAuthService>()),
    )
    ..registerSingleton<WebUnnSourceApiHelper>(
      () =>
          WebUnnSourceApiHelper(authorizationService: get<SourceAuthService>()),
    )
    // =========================================================================
    // 3. АУТЕНТИФИКАЦИЯ И АВТОРИЗАЦИЯ
    // =========================================================================
    ..registerSingleton<UnnAuthService>(
      () => UnnAuthServiceImpl(
        get<OnlineStatusData>(),
        get<AuthDataProvider>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<SourceAuthService>(
      () =>
          SourceAuthServiceImpl(get<OnlineStatusData>(), get<LoggerService>()),
    )
    ..registerSingleton<AuthDataProvider>(
      () => AuthorisationDataProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<AuthRefreshService>(
      () => AuthRefreshServiceImpl(
        get<AuthDataProvider>(),
        get<UnnAuthService>(),
        get<StorageService>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<OnlineRequestService>(
      () => OnlineRequestServiceImpl(
        get<UnnAuthService>(),
        get<AuthRefreshService>(),
        get<OnlineStatusData>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<StreamAuthService>(
      () => StreamAuthServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    // =========================================================================
    // 4. КОНФИГУРАЦИЯ И МЕТАДАННЫЕ
    // =========================================================================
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
    )
    // =========================================================================
    // 5. ПОЛЬЗОВАТЕЛЬ И ПРОФИЛЬ
    // =========================================================================
    ..registerSingleton<ProfileOfCurrentUserService>(
      () => ProfileOfCurrentUserServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<SearchIdOnPortalService>(
      () => SearchIdOnPortalServiceImpl(
        get<ProfileOfCurrentUserService>(),
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
        get<CurrentUserSyncStorage>(),
      ),
    )
    ..registerSingleton<UserDataProvider>(
      () => UserDataProviderImpl(get<StorageService>(), get<LoggerService>()),
    )
    ..registerSingleton<CurrentUserSyncStorage>(
      () => CurrentUserSyncStorage(
        get<UserDataProvider>(),
        get<ProfileOfCurrentUserService>(),
        get<AppOpenTracker>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<ProfileService>(
      () => ProfileServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<FileDataService>(
      () => FileDataServiceImpl(
        get<UnnAuthService>(),
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<ProfileSearchService>(
      () => ProfileSearchServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<LecturerProfileService>(
      () => LecturerProfileServiceImpl(
        get<LoggerService>(),
        get<ProfileSearchService>(),
        get<ProfileService>(),
      ),
    )
    ..registerSingleton<PeopleSearchRepository>(
      () => PeopleSearchRepositoryImpl(
        get<ProfileSearchService>(),
        get<OnlineRequestService>(),
        get<LoggerService>(),
      ),
    )
    // =========================================================================
    // 6. РАСПИСАНИЕ И УСПЕВАЕМОСТЬ
    // =========================================================================
    ..registerSingleton<ScheduleService>(
      () => ScheduleServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
        getApiHelper(HostType.unnRasp),
      ),
    )
    ..registerSingleton<ExportScheduleService>(
      () => ExportScheduleServiceImpl(getApiHelper(HostType.unnPortal)),
    )
    ..registerSingleton<OfflineScheduleProvider>(
      () => OfflineScheduleProviderImpl(
        get<StorageService>(),
        get<LoggerService>(),
        get<ScheduleWidgetPlatform>(),
      ),
    )
    ..registerSingleton<OfflineScheduleService>(
      () => OfflineScheduleServiceImpl(get<OfflineScheduleProvider>()),
    )
    ..registerSingleton<ScheduleActivitySettingsProvider>(
      () => ScheduleActivitySettingsProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<ScheduleActivityPlatform>(
      () => ScheduleActivityPlatform(get<LoggerService>()),
    )
    ..registerSingleton<ScheduleWidgetPlatform>(
      () => ScheduleWidgetPlatformImpl(
        get<LoggerService>(),
        accentColor: (subject) => UnnMobileColors
            .defaultScheduleSubjectTypeColors[subject.subjectTypeEnum]!
            .toARGB32(),
      ),
    )
    ..registerSingleton<ScheduleWidgetService>(
      () => ScheduleWidgetServiceImpl(
        get<CurrentUserSyncStorage>(),
        get<AuthDataProvider>(),
        get<ScheduleService>(),
        get<SearchIdOnPortalService>(),
        get<OfflineScheduleService>(),
        get<ScheduleWidgetPlatform>(),
        get<OnlineRequestService>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<ScheduleSearchHistoryService>(
      () => ScheduleSearchHistoryServiceImpl(
        get<StorageService>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<CurriculumService>(
      () => CurriculumServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<GradeBookService>(
      () => GradeBookServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MarkBySubjectProvider>(
      () => MarkBySubjectProviderImpl(
        get<StorageService>(),
        get<LoggerService>(),
      ),
    )
    // =========================================================================
    // 7. БЛОГ, ЛЕНТА И КОНТЕНТ
    // =========================================================================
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
    )
    // =========================================================================
    // 8. СЕРТИФИКАТЫ
    // =========================================================================
    ..registerSingleton<CertificatesService>(
      () => CertificatesServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<CertificatePathService>(
      () => CertificatePathServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<CertificateDownloaderService>(
      () => CertificateDownloaderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    // =========================================================================
    // 9. ДИСТАНЦИОННОЕ ОБУЧЕНИЕ (UNN SOURCE)
    // =========================================================================
    ..registerSingleton<DistanceCourseSemesterService>(
      () => DistanceCourseSemesterServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<DistanceCourseService>(
      () => DistanceCourseServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<WebinarService>(
      () => WebinarServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<DistanceLearningDownloaderService>(
      () => DistanceLearningDownloaderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<SessionCheckerService>(
      () => SessionCheckerServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    // =========================================================================
    // 10. СООБЩЕНИЯ И ДИАЛОГИ
    // =========================================================================
    ..registerSingleton<MessageIgnoredKeysProvider>(
      () => MessageIgnoredKeysProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<MessageIgnoreService>(
      () => MessageIgnoreServiceImpl(get<MessageIgnoredKeysProvider>()),
    )
    ..registerSingleton<MessageReactionFetcherService>(
      () => MessageReactionFetcherServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageReactionMutatorService>(
      () => MessageReactionMutatorServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageReactionServiceAggregator>(
      () => MessageReactionServiceAggregatorImpl(
        get<MessageReactionFetcherService>(),
        get<MessageReactionMutatorService>(),
      ),
    )
    ..registerSingleton<MessageFetcherService>(
      () => MessageFetcherServiceImpl(
        get<MessageReactionServiceAggregator>(),
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageSenderService>(
      () => MessageSenderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageUpdaterService>(
      () => MessageUpdaterServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageRemoverService>(
      () => MessageRemoverServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageFileSenderService>(
      () => MessageFileSenderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageReaderService>(
      () => MessageReaderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageServiceAggregator>(
      () => MessageServiceAggregatorImpl(
        get<MessageFetcherService>(),
        get<MessageSenderService>(),
        get<MessageUpdaterService>(),
        get<MessageRemoverService>(),
        get<MessageFileSenderService>(),
        get<MessageReaderService>(),
      ),
    )
    ..registerSingleton<DialogService>(
      () => DialogServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<DialogSearchService>(
      () => DialogSearchServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    // =========================================================================
    // 11. РЕЙТИНГИ И РЕАКЦИИ (ОБЩИЕ)
    // Управление реакциями и рейтингами вне контекста сообщений
    // =========================================================================
    ..registerSingleton<ReactionRatingListService>(
      () => ReactionRatingListServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<ReactionActionService>(
      () => ReactionActionServiceImpl(
        get<CurrentUserSyncStorage>(),
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    // =========================================================================
    // 12. ФАБРИКИ VIEWMODEL
    // =========================================================================
    ..registerSingleton<AttachedFileViewModelFactory>(
      AttachedFileViewModelFactory.new,
    )
    ..registerSingleton<ProfileViewModelFactory>(ProfileViewModelFactory.new)
    ..registerSingleton<ReactionViewModelFactory>(ReactionViewModelFactory.new)
    ..registerSingleton<MessageReactionViewModelFactory>(
      MessageReactionViewModelFactory.new,
    )
    ..registerSingleton<FeedPostViewModelFactory>(FeedPostViewModelFactory.new)
    ..registerSingleton<FeedCommentViewModelFactory>(
      FeedCommentViewModelFactory.new,
    )
    ..registerSingleton<MainPageRoutesViewModelsFactory>(
      () => MainPageRoutesViewModelsFactory(
        get<UnnAuthService>(),
        createViewModel: <T extends BaseViewModel>() => get<T>(),
      ),
    )
    // =========================================================================
    // 13. VIEWMODELS ЭКРАНОВ И КОМПОНЕНТОВ
    // =========================================================================
    ..registerDependency(
      () => LoadingPageViewModel(
        get<LoggerService>(),
        get<AuthRefreshService>(),
        get<GitResourceRepository<LoadingPageCatalog>>(),
        get<LogoDownloaderService>(),
        get<CurrentUserSyncStorage>(),
        get<GitResourceRepository<BirthdayGreetingCatalog>>(),
        get<AppThemeController>(),
      ),
    )
    ..registerDependency(
      () => AuthPageViewModel(
        get<AuthDataProvider>(),
        get<UnnAuthService>(),
        get<LoggerService>(),
      ),
    )
    ..registerDependency(
      () => CertificatesViewModel(get<CertificatesService>()),
    )
    ..registerDependency(
      () => CertificateItemViewModel(
        get<CertificatePathService>(),
        get<CertificateDownloaderService>(),
      ),
    )
    ..registerDependency(
      () => FeedScreenViewModel(
        get<LastFeedLoadDateTimeProvider>(),
        get<BlogPostProvider>(dependencyName: BlogPostType.regular.stringValue),
        get<StreamAuthService>(),
        get<RefreshBlogPostService>(),
        get<BlogPostPaginationService>(),
        get<BlogPostSearchService>(),
        get<OnlineRequestService>(),
      ),
    )
    ..registerDependency(
      () => GradesScreenViewModel(
        get<GradeBookService>(),
        get<MarkBySubjectProvider>(),
        get<CurriculumService>(),
        get<CurrentUserSyncStorage>(),
        get<OnlineRequestService>(),
      ),
    )
    ..registerDependency(
      () => PeopleScreenViewModel(get<PeopleSearchRepository>()),
    )
    ..registerDependency(
      () => SettingsScreenViewModel(
        get<AppThemeController>(),
        get<StorageService>(),
        get<UnnAuthService>(),
        get<SourceAuthService>(),
        get<ScheduleWidgetService>(),
        get<ScheduleActivityPlatform>(),
        get<LoggerService>(),
      ),
    )
    ..registerDependency<DonationsViewModel>(
      () => DonationsViewModel(get<AppThemeController>()),
    )
    ..registerDependency(
      () => ScheduleScreenViewModel(
        get<CurrentUserSyncStorage>(),
        get<SearchIdOnPortalService>(),
        get<ScheduleService>(),
        get<ScheduleSearchHistoryService>(),
        get<ExportScheduleService>(),
        get<OfflineScheduleService>(),
        get<OnlineRequestService>(),
      ),
    )
    ..registerDependency(
      () => SourcePageViewModel(
        get<DistanceCourseSemesterService>(),
        get<DistanceCourseService>(),
        get<AuthDataProvider>(),
        get<SourceAuthService>(),
        get<DistanceLearningDownloaderService>(),
        get<WebinarService>(),
        get<SessionCheckerService>(),
      ),
    )
    ..registerDependency(
      () => ChatScreenViewModel(
        get<DialogService>(),
        get<CurrentUserSyncStorage>(),
        get<DialogSearchService>(),
        get<OnlineRequestService>(),
      ),
    )
    ..registerDependency(
      () => ChatInsideViewModel(
        get<MainPageRoutesViewModelsFactory>(),
        get<MessageServiceAggregator>(),
        get<CurrentUserSyncStorage>(),
        get<OnlineRequestService>(),
      ),
    )
    ..registerDependency(
      () => AboutViewModel(get<GitResourceRepository<AuthorsCatalog>>()),
    );

  // =========================================================================
  // 14. ДИНАМИЧЕСКАЯ РЕГИСТРАЦИЯ
  // =========================================================================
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
