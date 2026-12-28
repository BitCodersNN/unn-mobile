// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:dio/dio.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/constants/api/ajax_action.dart';
import 'package:unn_mobile/core/constants/api/path.dart';
import 'package:unn_mobile/core/misc/dio_interceptor/response_data_type.dart';
import 'package:unn_mobile/core/misc/dio_options_factory/options_with_timeout_and_expected_type_factory.dart';
import 'package:unn_mobile/core/misc/json/json_iterable_parser.dart';
import 'package:unn_mobile/core/misc/json/json_utils.dart';
import 'package:unn_mobile/core/misc/objects_with_pagination.dart';
import 'package:unn_mobile/core/misc/response_status_validator.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/featured_blog_post_action/important_blog_post_users_service.dart';

class _DataKeys {
  static const String postId = 'params[POST_ID]';
  static const String name = 'params[NAME]';
  static const String value = 'params[VALUE]';
  static const String pageNumber = 'params[PAGE_NUMBER]';
  static const String pathToUser = 'params[PATH_TO_USER]';
  static const String nameTemplate = 'params[NAME_TEMPLATE]';
}

class _DataValue {
  static const String name = 'BLOG_POST_IMPRTNT';
  static const String value = 'Y';
  static const String pathToUser = '/company/personal/user/#user_id#/';
  static const String nameTemplate = '#LAST_NAME# #NAME# #SECOND_NAME#';
}

class _JsonKeys {
  static const String recordCount = 'RecordCount';
  static const String data = 'data';
  static const String items = 'items';
}

class _ErrorMessages {
  static const String invalidItems = 'Invalid important post users collection';
}

class ImportantBlogPostUsersServiceImpl
    implements ImportantBlogPostUsersService {
  final LoggerService _loggerService;
  final ApiHelper _apiHelper;

  ImportantBlogPostUsersServiceImpl(this._loggerService, this._apiHelper);

  @override
  Future<int?> getTotalUserCount(int postId) async {
    final responseData = await _getResponseData(postId);
    if (responseData == null) {
      return null;
    }
    return _parseRecordCount(responseData[_JsonKeys.recordCount]);
  }

  @override
  Future<List<UserShortInfo>?> getUsers(
    int postId, [
    int pageNumber = 1,
  ]) async => (await getUsersPage(postId, pageNumber))?.items;

  @override
  Future<ResultWithTotal<UserShortInfo>?> getUsersPage(
    int postId, [
    int pageNumber = 1,
  ]) async {
    final responseData = await _getResponseData(postId, pageNumber);
    if (responseData == null) {
      return null;
    }

    try {
      final items = extractJsonIterable(
        responseData[_JsonKeys.items],
        errorMessage: _ErrorMessages.invalidItems,
      );
      final users = parseJsonIterable<UserShortInfo>(
        items,
        UserShortInfo.fromJsonImportantBlogPost,
        _loggerService,
      );
      final total =
          _parseRecordCount(responseData[_JsonKeys.recordCount]) ??
          users.length;
      return ResultWithTotal(items: users, total: total);
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }
  }

  int? _parseRecordCount(Object? rawValue) => switch (rawValue) {
    final int value => value,
    final String value => int.tryParse(value),
    _ => null,
  };

  Future<JsonMap?> _getResponseData(int postId, [int pageNumber = 1]) async {
    Response response;
    try {
      response = await _apiHelper.post(
        path: ApiPath.ajax,
        queryParameters: {
          AjaxActionStrings.actionKey: AjaxActionStrings.importantBlogPostUsers,
        },
        data: {
          _DataKeys.postId: postId,
          _DataKeys.pageNumber: pageNumber,
          _DataKeys.name: _DataValue.name,
          _DataKeys.value: _DataValue.value,
          _DataKeys.pathToUser: _DataValue.pathToUser,
          _DataKeys.nameTemplate: _DataValue.nameTemplate,
        },
        options: OptionsWithTimeoutAndExpectedTypeFactory.options(
          15,
          ResponseDataType.jsonMap,
        ),
      );
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }

    if (!ResponseStatusValidator.validate(response.data, _loggerService)) {
      return null;
    }

    return (response.data as JsonMap)[_JsonKeys.data] as JsonMap?;
  }
}
