// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/app/navigation/main_page_restoration.dart';
import 'package:unn_mobile/core/aggregators/interfaces/message_service_aggregator.dart';
import 'package:unn_mobile/core/misc/schedule_activity/schedule_activity_platform.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/about/authors_catalog.dart';
import 'package:unn_mobile/core/models/birthday/birthday_greeting_catalog.dart';
import 'package:unn_mobile/core/models/feed/blog_post_type.dart';
import 'package:unn_mobile/core/models/loading_page/loading_page_catalog.dart';
import 'package:unn_mobile/core/providers/interfaces/authorisation/auth_data_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/feed/blog_post_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/feed/last_feed_load_date_time_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/grade_book/mark_by_subject_provider.dart';
import 'package:unn_mobile/core/repositories/interfaces/git/git_resource_repository.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/authorisation_refresh_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/source_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/stream_auth_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/unn_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificate_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificate_path_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificates_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/app_theme_controller.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/online_request_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/search_id_on_portal_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_semester_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_learning_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/session_checker_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/webinar_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_receivers/blog_post_pagination_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_receivers/refresh_blog_post_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/blog_post_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/grade_book/curriculum_service.dart';
import 'package:unn_mobile/core/services/interfaces/grade_book/grade_book_service.dart';
import 'package:unn_mobile/core/services/interfaces/loading_page/logo_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/export_schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/offline_schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/schedule_search_history_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/schedule_service.dart';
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

void registerViewModels(Injector injector) {
  final get = injector.get;
  T createViewModel<T extends BaseViewModel>() => get<T>();

  injector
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
        createViewModel: createViewModel,
      ),
    )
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
        initialWeekStart: get<MainPageRestoration>().weekStart,
        onWeekChanged: get<MainPageRestoration>().rememberWeek,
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
        get<MainPageRoutesViewModelsFactory>()
            .getOrCreate<ChatScreenViewModel>(),
        get<MessageServiceAggregator>(),
        get<CurrentUserSyncStorage>(),
        get<OnlineRequestService>(),
      ),
    )
    ..registerDependency(
      () => AboutViewModel(get<GitResourceRepository<AuthorsCatalog>>()),
    );
}
