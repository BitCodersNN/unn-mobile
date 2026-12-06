// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/misc/objects_with_pagination.dart';
import 'package:unn_mobile/core/models/profile/search_filter.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/online_request_service.dart';
import 'package:unn_mobile/core/services/interfaces/profile/profile_search_service.dart';
import 'package:unn_mobile/features/people/data/person_preview_mapper.dart';
import 'package:unn_mobile/features/people/domain/people_search_repository.dart';
import 'package:unn_mobile/features/people/domain/people_search_result.dart';
import 'package:unn_mobile/features/people/domain/person_preview.dart';
import 'package:unn_mobile/features/people/domain/person_search_mode.dart';

class PeopleSearchRepositoryImpl implements PeopleSearchRepository {
  final ProfileSearchService _searchService;
  final OnlineRequestService _onlineRequestService;
  final LoggerService _logger;

  PeopleSearchRepositoryImpl(
    this._searchService,
    this._onlineRequestService,
    this._logger,
  );

  @override
  Future<PeopleSearchResult?> search({
    required PersonSearchMode mode,
    required String query,
    int offset = 0,
    int count = 20,
  }) => _onlineRequestService.executeAuthorized(
    () => _fetch(mode, query, offset, count),
  );

  Future<PeopleSearchResult?> _fetch(
    PersonSearchMode mode,
    String query,
    int offset,
    int count,
  ) => switch (mode) {
    PersonSearchMode.students => _fetchAndMap(
      () => _searchService.getStudents(
        SearchFilter(globalFilter: query),
        ordinalNumberFirst: offset,
        count: count,
      ),
      mapStudentPreview,
    ),
    PersonSearchMode.employees => _fetchAndMap(
      () => _searchService.getEmployees(
        EmployeeSearchFilter(globalFilter: query),
        ordinalNumberFirst: offset,
        count: count,
      ),
      mapEmployeePreview,
    ),
  };

  Future<PeopleSearchResult?> _fetchAndMap<T>(
    Future<ResultWithTotal<T>?> Function() request,
    PersonPreview Function(T) mapper,
  ) async {
    final ResultWithTotal<T>? result;
    try {
      result = await request();
    } catch (error, stack) {
      _logger.logError(error, stack);
      return null;
    }
    if (result == null) {
      return null;
    }
    return PeopleSearchResult(
      items: List.unmodifiable(result.items.map(mapper)),
      total: result.total,
    );
  }
}
