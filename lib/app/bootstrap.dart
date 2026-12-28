// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:injector/injector.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:unn_mobile/app/app.dart';
import 'package:unn_mobile/app/di/app_dependencies.dart';
import 'package:unn_mobile/app/di/app_routes.dart';
import 'package:unn_mobile/app/shell/menu/menu_order_provider.dart';
import 'package:unn_mobile/app/shell/navigation_preferences.dart';
import 'package:unn_mobile/core/misc/app_settings.dart';
import 'package:unn_mobile/core/misc/schedule_activity/schedule_activity_platform.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/services/interfaces/common/app_theme_controller.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/palette_link_platform.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule_widget/schedule_widget_platform.dart';
import 'package:unn_mobile/core/services/interfaces/schedule_widget/schedule_widget_service.dart';
import 'package:unn_mobile/core/viewmodels/factories/main_page_routes_view_models_factory.dart';
import 'package:unn_mobile/firebase_options.dart';
import 'package:unn_mobile/shared/infrastructure/window/ios_window_regions.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final certificate = await PlatformAssetBundle().load('assets/ca/unn-ru.pem');
  SecurityContext.defaultContext.setTrustedCertificatesBytes(
    certificate.buffer.asUint8List(),
  );

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on Exception catch (e) {
    debugPrint('Firebase initialization failed: ${e.runtimeType}');
  }

  final injector = Injector.appInstance;
  final get = injector.get;
  registerDependencies(
    injector,
    restorationBucket: Platform.isAndroid
        ? await WidgetsBinding.instance.restorationManager.rootBucket
        : null,
  );

  AppSettings.optionsSaved.subscribe(
    (_) => _updateAnalyticsSettings(get<LoggerService>()),
  );

  final navigationPreferences = NavigationPreferences(
    get<StorageService>(),
    get<MenuOrderProvider>(),
    onTabBarSaved: AppSettings.optionsSaved.broadcast,
  );
  await navigationPreferences.load();
  await AppSettings.load();
  final themeController = get<AppThemeController>();
  await themeController.load();
  final logger = get<LoggerService>();

  if (!kDebugMode) {
    FlutterError.onError = logger.handleFlutterFatalError;

    PlatformDispatcher.instance.onError = (error, stack) {
      logger.logError(error, stack, fatal: true);
      return true;
    };
  }

  await initializeDateFormatting('ru_RU', null);
  if (Platform.isIOS) {
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }
  runApp(
    UnnMobile(
      windowRegions: Platform.isIOS ? IosWindowRegions.watch() : null,
      themeController: themeController,
      routesViewModelsFactory: get<MainPageRoutesViewModelsFactory>(),
      currentUserStorage: get<CurrentUserSyncStorage>(),
      scheduleWidgetPlatform: get<ScheduleWidgetPlatform>(),
      scheduleWidgetService: get<ScheduleWidgetService>(),
      scheduleActivityPlatform: get<ScheduleActivityPlatform>(),
      paletteLinkPlatform: get<PaletteLinkPlatform>(),
      loggerService: logger,
      navigationPreferences: navigationPreferences,
      createRouter: (initialDestination) => createAppRouter(
        injector,
        preferences: navigationPreferences,
        initialDestination: initialDestination,
      ),
    ),
  );
}

Future<void> _updateAnalyticsSettings(LoggerService logger) async {
  final isEnabled = !kDebugMode && AppSettings.analyticsEnabled;
  try {
    await Future.wait([
      FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(isEnabled),
      FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(isEnabled),
    ]);
  } catch (e) {
    logger.logError(e, StackTrace.current);
  }
}
