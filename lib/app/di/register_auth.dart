// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/host_type.dart';
import 'package:unn_mobile/core/misc/app_open_tracker.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/common/online_status_data.dart';
import 'package:unn_mobile/core/providers/implementations/authorisation/authorisation_data_provider_impl.dart';
import 'package:unn_mobile/core/providers/implementations/profile/user_data_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/authorisation/auth_data_provider.dart';
import 'package:unn_mobile/core/providers/interfaces/profile/user_data_provider.dart';
import 'package:unn_mobile/core/services/implementations/authentication/source_auth_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/authentication/stream_auth_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/authentication/unn_auth_refresh_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/authentication/unn_auth_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/file_data_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/online_request_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/common/search_id_on_portal_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/lecturer_profile_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/profile_of_current_user_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/profile_search_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/profile/profile_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/authorisation_refresh_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/source_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/stream_auth_service.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/unn_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/file_data_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/online_request_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/search_id_on_portal_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/lecturer_profile_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/profile_of_current_user_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/profile_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/profile_service.dart';

void registerAuth(
  Injector injector,
  ApiHelper Function(HostType) getApiHelper,
) {
  final get = injector.get;

  injector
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
    );
}
