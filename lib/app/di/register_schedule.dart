// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/host_type.dart';
import 'package:unn_mobile/core/misc/schedule_activity/schedule_activity_platform.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/providers/implementations/schedule/offline_schedule_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/schedule_activity/schedule_activity_settings_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/authorisation/auth_data_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/schedule/offline_schedule_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/schedule_activity/schedule_activity_settings_provider.dart';
import 'package:unn_mobile/core/services/implementations/schedule/export_schedule_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule/offline_schedule_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule/schedule_search_history_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule/schedule_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule_widget/schedule_widget_platform_impl.dart';
import 'package:unn_mobile/core/services/implementations/schedule_widget/schedule_widget_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/online_request_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/search_id_on_portal_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/export_schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/offline_schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/schedule_search_history_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule/schedule_service.dart';
import 'package:unn_mobile/core/services/interfaces/schedule_widget/schedule_widget_platform.dart';
import 'package:unn_mobile/core/services/interfaces/schedule_widget/schedule_widget_service.dart';
import 'package:unn_mobile/ui/unn_mobile_colors.dart';

void registerSchedule(
  Injector injector,
  ApiHelper Function(HostType) getApiHelper,
) {
  final get = injector.get;

  injector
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
    );
}
