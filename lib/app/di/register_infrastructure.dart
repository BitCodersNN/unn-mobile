// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/app/shell/menu/menu_order_provider.dart';
import 'package:unn_mobile/app/shell/menu/menu_order_provider_impl.dart';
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
import 'package:unn_mobile/core/misc/app_open_tracker.dart';
import 'package:unn_mobile/core/misc/app_settings.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/common/online_status_data.dart';
import 'package:unn_mobile/core/providers/implementations/common/app_theme_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/common/app_theme_provider.dart';
import 'package:unn_mobile/core/services/implementations/common/app_theme_controller_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/console_logger_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/firebase_logger_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/palette_link_platform_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/storage_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/reaction_action_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/feed/reaction_rating_list_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/source_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/unn_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/app_theme_controller.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/palette_link_platform.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/reaction_action_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/reaction_rating_list_service.dart';

void registerInfrastructure(
  Injector injector,
  ApiHelper Function(HostType) getApiHelper,
) {
  final get = injector.get;

  injector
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
    );
}
