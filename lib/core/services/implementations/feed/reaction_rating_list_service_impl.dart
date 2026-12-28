// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:dio/dio.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/constants/api/ajax_action.dart';
import 'package:unn_mobile/core/constants/api/path.dart';
import 'package:unn_mobile/core/constants/rating_list_strings.dart';
import 'package:unn_mobile/core/misc/dio_interceptor/response_data_type.dart';
import 'package:unn_mobile/core/misc/dio_options_factory/options_with_timeout_and_expected_type_factory.dart';
import 'package:unn_mobile/core/misc/json/json_iterable_parser.dart';
import 'package:unn_mobile/core/misc/json/json_utils.dart';
import 'package:unn_mobile/core/misc/response_status_validator.dart';
import 'package:unn_mobile/core/models/feed/rating_list.dart';
import 'package:unn_mobile/core/models/feed/vote_key_signed.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/feed/reaction_rating_list_service.dart';

class _JsonKeys {
  static const data = 'data';
  static const items = 'items';
  static const reactions = 'reactions';
}

class _ErrorMessages {
  static const invalidItems = 'Invalid reaction users collection';
  static const invalidReactions = 'Invalid reactions count map';
}

class ReactionRatingListServiceImpl implements ReactionRatingListService {
  static const int _reactionCountPerPage = 20;
  static const int _timeoutSeconds = 30;

  final LoggerService _loggerService;
  final ApiHelper _apiHelper;

  ReactionRatingListServiceImpl(this._loggerService, this._apiHelper);

  @override
  Future<RatingList?> getReactionListByReaction({
    required String voteKeySigned,
    required ReactionType reactionType,
    int pageNumber = 1,
  }) async {
    final parsedKey = VoteKeySigned.tryParse(voteKeySigned);
    if (parsedKey == null) {
      return null;
    }

    final data = await _fetchRatingListData({
      RatingListStrings.voteTypeId: parsedKey.typeId,
      RatingListStrings.voteKeySigned: parsedKey.raw,
      RatingListStrings.voteEntityId: parsedKey.entityId,
      RatingListStrings.voteListPage: pageNumber.toString(),
      RatingListStrings.voteReaction: reactionType.name,
      RatingListStrings.pathToUserProfile:
          RatingListStrings.valueOfpathToUserProfile,
    });
    if (data == null) {
      return null;
    }

    try {
      final rawItems = data[_JsonKeys.items];
      final items = switch (rawItems) {
        final JsonMap map => map.values,
        final List<Object?> list => list,
        _ => throw const FormatException(_ErrorMessages.invalidItems),
      };
      final users = parseJsonIterable<UserShortInfo>(
        items,
        UserShortInfo.fromBitrixJson,
        _loggerService,
      );
      return RatingList.ratingList({reactionType: users.toSet()});
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }
  }

  @override
  Future<Map<ReactionType, int>?> getNumbersOfReactions({
    required String voteKeySigned,
  }) async {
    final parsedKey = VoteKeySigned.tryParse(voteKeySigned);
    if (parsedKey == null) {
      return null;
    }

    final data = await _fetchRatingListData({
      RatingListStrings.voteTypeId: parsedKey.typeId,
      RatingListStrings.voteKeySigned: parsedKey.raw,
      RatingListStrings.voteEntityId: parsedKey.entityId,
      RatingListStrings.pathToUserProfile:
          RatingListStrings.valueOfpathToUserProfile,
    });
    if (data == null) {
      return null;
    }

    try {
      final rawReactions = data[_JsonKeys.reactions];
      if (rawReactions is List && rawReactions.isEmpty) {
        return <ReactionType, int>{};
      }
      if (rawReactions is! JsonMap) {
        throw const FormatException(_ErrorMessages.invalidReactions);
      }

      final numbersOfReactions = <ReactionType, int>{};
      for (final entry in rawReactions.entries) {
        final type = ReactionType.fromString(entry.key);
        final count = switch (entry.value) {
          final int value => value,
          final String value => int.tryParse(value),
          _ => null,
        };
        if (type != null && count != null && count > 0) {
          numbersOfReactions[type] = count;
        }
      }
      return numbersOfReactions;
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }
  }

  @override
  Future<RatingList?> getRatingList({required String voteKeySigned}) async {
    final numbersOfReactions = await getNumbersOfReactions(
      voteKeySigned: voteKeySigned,
    );
    if (numbersOfReactions == null) {
      return null;
    }
    if (numbersOfReactions.isEmpty) {
      return RatingList();
    }

    final futures = <Future<RatingList?>>[];
    for (final entry in numbersOfReactions.entries) {
      final totalPages =
          (entry.value + _reactionCountPerPage - 1) ~/ _reactionCountPerPage;
      for (var pageNumber = 1; pageNumber <= totalPages; pageNumber++) {
        futures.add(
          getReactionListByReaction(
            voteKeySigned: voteKeySigned,
            reactionType: entry.key,
            pageNumber: pageNumber,
          ),
        );
      }
    }

    final ratingLists = await Future.wait(futures);
    final combinedList = RatingList();
    for (final ratingList in ratingLists) {
      ratingList?.ratingList.forEach(combinedList.addReactions);
    }

    return combinedList;
  }

  Future<JsonMap?> _fetchRatingListData(Map<String, dynamic> body) async {
    final Response response;
    try {
      response = await _apiHelper.post(
        path: ApiPath.ajax,
        queryParameters: {
          AjaxActionStrings.actionKey: AjaxActionStrings.ratingList,
        },
        data: body,
        options: OptionsWithTimeoutAndExpectedTypeFactory.options(
          _timeoutSeconds,
          ResponseDataType.jsonMap,
        ),
      );
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }

    try {
      final json = response.data! as JsonMap;
      if (!ResponseStatusValidator.validate(json, _loggerService)) {
        return null;
      }
      return json[_JsonKeys.data]! as JsonMap;
    } catch (error, stackTrace) {
      _loggerService.logError(error, stackTrace);
      return null;
    }
  }
}
