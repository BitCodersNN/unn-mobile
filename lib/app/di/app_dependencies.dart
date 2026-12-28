// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/app/di/register_auth.dart';
import 'package:unn_mobile/app/di/register_chat.dart';
import 'package:unn_mobile/app/di/register_education.dart';
import 'package:unn_mobile/app/di/register_feed.dart';
import 'package:unn_mobile/app/di/register_git_resources.dart';
import 'package:unn_mobile/app/di/register_infrastructure.dart';
import 'package:unn_mobile/app/di/register_schedule.dart';
import 'package:unn_mobile/app/di/register_view_models.dart';
import 'package:unn_mobile/app/navigation/main_page_restoration.dart';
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
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';

void registerDependencies(
  Injector injector, {
  RestorationBucket? restorationBucket,
}) {
  final get = injector.get;

  ApiHelper getApiHelper(HostType host) => switch (host) {
    HostType.github => get<GithubApiHelper>(),
    HostType.githubRaw => get<GitHubRawApiHelper>(),
    HostType.unnMobile =>
      kIsWeb ? get<WebUnnMobileApiHelper>() : get<UnnMobileApiHelper>(),
    HostType.unnPortal =>
      kIsWeb ? get<WebUnnPortalApiHelper>() : get<UnnPortalApiHelper>(),
    HostType.unnSource =>
      kIsWeb ? get<WebUnnSourceApiHelper>() : get<UnnSourceApiHelper>(),
    HostType.unnRasp => get<RaspApiHelper>(),
  };

  registerInfrastructure(injector, getApiHelper);
  registerAuth(injector, getApiHelper);
  registerGitResources(injector, getApiHelper);
  registerSchedule(injector, getApiHelper);
  registerEducation(injector, getApiHelper);
  registerFeed(injector, getApiHelper);
  registerChat(injector, getApiHelper);
  injector.registerSingleton<MainPageRestoration>(
    () => MainPageRestoration(
      restorationBucket,
      () => get<CurrentUserSyncStorage>().currentUserData?.userId,
    ),
  );
  registerViewModels(injector);
}
