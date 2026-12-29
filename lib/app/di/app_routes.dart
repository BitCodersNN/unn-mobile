// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/app/navigation/app_router.dart';
import 'package:unn_mobile/app/navigation/main_page_restoration.dart';
import 'package:unn_mobile/app/navigation/main_page_routing.dart';
import 'package:unn_mobile/app/shell/main_page.dart';
import 'package:unn_mobile/app/shell/more_page.dart';
import 'package:unn_mobile/app/shell/navigation_preferences.dart';
import 'package:unn_mobile/core/misc/app_open_tracker.dart';
import 'package:unn_mobile/core/misc/app_settings.dart';
import 'package:unn_mobile/core/misc/birthday/birthday_greeting_manager.dart';
import 'package:unn_mobile/core/misc/giveaway_promo/giveaway_promo_manager.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/common/online_status_data.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/viewmodels/auth_page/auth_page_view_model.dart';
import 'package:unn_mobile/core/viewmodels/factories/profile_view_model_factory.dart';
import 'package:unn_mobile/core/viewmodels/loading_page/loading_page_view_model.dart';
import 'package:unn_mobile/ui/views/auth_page/auth_page.dart';
import 'package:unn_mobile/ui/views/loading_page/loading_page.dart';

AppRouter createAppRouter(
  Injector injector, {
  required NavigationPreferences preferences,
  required Future<String?> initialDestination,
}) {
  final get = injector.get;
  final userStorage = get<CurrentUserSyncStorage>();
  final onlineStatus = get<OnlineStatusData>().notifier;

  return AppRouter(
    restoration: get<MainPageRestoration>(),
    initialDestination: initialDestination,
    userType: userStorage,
    tabPaths: preferences.tabPaths,
    showTabBarDate: AppSettings.showTabBarDate,
    buildLoadingPage: (_) =>
        LoadingPage(createModel: get<LoadingPageViewModel>),
    buildAuthPage: (_) => AuthPage(
      createModel: get<AuthPageViewModel>,
      appOpenTracker: get<AppOpenTracker>(),
    ),
    buildShell: (_, _, shell) => MainPage(
      shell: shell,
      preferences: preferences,
      onlineStatus: onlineStatus,
      userStorage: userStorage,
      appOpenTracker: get<AppOpenTracker>(),
      birthdayGreetingManager: get<BirthdayGreetingManager>(),
      giveawayPromoManager: get<GiveawayPromoManager>(),
    ),
    routes: buildMainPageRoutes(
      preferences: preferences,
      buildMorePage: (_) => MorePage(
        preferences: preferences,
        onlineStatus: onlineStatus,
        userStorage: userStorage,
        birthdayGreetingManager: get<BirthdayGreetingManager>(),
        createProfileModel:
            get<ProfileViewModelFactory>().getCurrentUserViewModel,
        logger: get<LoggerService>(),
      ),
    ),
  );
}
