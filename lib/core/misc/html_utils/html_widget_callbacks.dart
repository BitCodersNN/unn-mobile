// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'dart:async';

import 'package:injector/injector.dart';
import 'package:unn_mobile/core/misc/logging/diagnostic_event.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:url_launcher/url_launcher.dart';

FutureOr<bool> htmlWidgetOnTapUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !await launchUrl(uri)) {
    Injector.appInstance.get<LoggerService>().log(
      DiagnosticEvent.urlLaunchFailed,
    );
  }
  return true;
}
