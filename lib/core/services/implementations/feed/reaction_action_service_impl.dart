// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:dio/dio.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/constants/api/ajax_action.dart';
import 'package:unn_mobile/core/constants/api/analytics_label.dart';
import 'package:unn_mobile/core/constants/api/path.dart';
import 'package:unn_mobile/core/constants/rating_list_strings.dart';
import 'package:unn_mobile/core/misc/dio_interceptor/response_data_type.dart';
import 'package:unn_mobile/core/misc/dio_options_factory/options_with_timeout_and_expected_type_factory.dart';
import 'package:unn_mobile/core/misc/json/json_utils.dart';
import 'package:unn_mobile/core/misc/response_status_validator.dart';
import 'package:unn_mobile/core/misc/user/current_user_sync_storage.dart';
import 'package:unn_mobile/core/models/feed/rating_list.dart';
import 'package:unn_mobile/core/models/feed/vote_key_signed.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/reaction_action_service.dart';

class _KeysForReactionManagerJsonConverter {
  static const String data = 'data';
  static const String userData = 'user_data';
}

class ReactionActionServiceImpl implements ReactionActionService {
  final LoggerService _loggerService;
  final CurrentUserSyncStorage _currentUserSync;
  final ApiHelper _apiHelper;

  ReactionActionServiceImpl(
    this._currentUserSync,
    this._loggerService,
    this._apiHelper,
  );

  @override
  Future<UserShortInfo?> addReaction(
    ReactionType reactionType,
    String voteKeySigned,
  ) => _manageReaction(reactionType, voteKeySigned, RatingListStrings.plus);

  @override
  Future<bool> removeReaction(String voteKeySigned) async =>
      await _manageReaction(
        ReactionType.like,
        voteKeySigned,
        RatingListStrings.cancel,
      ) !=
      null;

  Future<UserShortInfo?> _manageReaction(
    ReactionType reactionType,
    String voteKeySigned,
    String action,
  ) async {
    final parsedKey = VoteKeySigned.tryParse(voteKeySigned);
    if (parsedKey == null) {
      return null;
    }

    final Map<String, dynamic> body = {
      RatingListStrings.voteTypeId: parsedKey.typeId,
      RatingListStrings.voteKeySigned: parsedKey.raw,
      RatingListStrings.voteEntityId: parsedKey.entityId,
      RatingListStrings.ratingVoteAction: action,
      RatingListStrings.voteReaction: reactionType.name,
    };

    final Response response;

    try {
      response = await _apiHelper.post(
        path: ApiPath.ajax,
        queryParameters: {
          AnalyticsLabel.b24statAction: AnalyticsLabel.addLike,
          AjaxActionStrings.actionKey: AjaxActionStrings.ratingVote,
        },
        data: body,
        options: OptionsWithTimeoutAndExpectedTypeFactory.options(
          60,
          ResponseDataType.jsonMap,
        ),
      );
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }

    dynamic jsonValue;
    if (!ResponseStatusValidator.validate(response.data, _loggerService)) {
      return null;
    }

    try {
      jsonValue =
          ((response.data
                  as JsonMap)[_KeysForReactionManagerJsonConverter.data]!
              as JsonMap)[_KeysForReactionManagerJsonConverter.userData];
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }

    if (jsonValue == false) {
      return null;
    }

    return _currentUserSync.currentUserData! as UserShortInfo;
  }
}
