// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:io';

import 'package:unn_mobile/core/misc/authorisation/refresh_session_and_retrieve_data.dart';
import 'package:unn_mobile/core/models/distance_learning/semester.dart'
    as legacy;
import 'package:unn_mobile/core/providers/interfaces/authorisation/auth_data_provider.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/source_authorisation_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_semester_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_learning_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/session_checker_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/webinar_service.dart';
import 'package:unn_mobile/features/materials/data/materials_mapper.dart';
import 'package:unn_mobile/features/materials/domain/materials_repository.dart';
import 'package:unn_mobile/features/materials/domain/semester.dart';
import 'package:unn_mobile/features/materials/domain/study_course.dart';
import 'package:unn_mobile/features/materials/domain/study_material.dart';
import 'package:unn_mobile/features/materials/domain/webinar.dart';

class MaterialsRepositoryImpl implements MaterialsRepository {
  final DistanceCourseSemesterService _semesterService;
  final DistanceCourseService _courseService;
  final WebinarService _webinarService;
  final DistanceLearningDownloaderService _downloaderService;
  final SessionCheckerService _sessionChecker;
  final SourceAuthService _sourceAuthService;
  final AuthDataProvider _authDataProvider;
  final LoggerService _logger;

  MaterialsRepositoryImpl(
    this._semesterService,
    this._courseService,
    this._webinarService,
    this._downloaderService,
    this._sessionChecker,
    this._sourceAuthService,
    this._authDataProvider,
    this._logger,
  );

  @override
  Future<List<Semester>?> getSemesters() =>
      _executeList(_semesterService.getSemesters, mapDomainSemester);

  @override
  Future<List<StudyCourse>?> getCourses({required Semester semester}) =>
      _executeForSemester(
        semester,
        (legacySemester) =>
            _courseService.getDistanceCourses(semester: legacySemester),
        mapStudyCourse,
      );

  @override
  Future<List<Webinar>?> getWebinars({required Semester semester}) =>
      _executeForSemester(
        semester,
        (legacySemester) =>
            _webinarService.getWebinars(semester: legacySemester),
        mapWebinar,
      );

  @override
  Future<File?> downloadFile({
    required StudyFile file,
    bool force = false,
  }) async {
    try {
      return await _downloaderService.downloadFile(
        fileName: file.name,
        downloadUrl: file.downloadUrl,
        force: force,
      );
    } catch (error, stack) {
      _logger.logError(error, stack);
      return null;
    }
  }

  Future<List<T>?> _executeForSemester<R, T>(
    Semester semester,
    Future<List<R>?> Function(legacy.Semester legacySemester) request,
    T Function(R item) mapper,
  ) async {
    final legacy.Semester legacySemester;
    try {
      legacySemester = mapLegacySemester(semester);
    } catch (error, stack) {
      _logger.logError(error, stack);
      return null;
    }

    return _executeList(() => request(legacySemester), mapper);
  }

  Future<List<T>?> _executeList<R, T>(
    Future<List<R>?> Function() request,
    T Function(R item) mapper,
  ) => _executeWithSession(() async {
    final items = await request();
    if (items == null) {
      return null;
    }
    return List.unmodifiable(items.map(mapper));
  });

  Future<T?> _executeWithSession<T>(Future<T?> Function() request) async {
    try {
      return await refreshSessionAndRetrieveData(
        _sessionChecker,
        _sourceAuthService,
        _authDataProvider,
        request,
      );
    } catch (error, stack) {
      _logger.logError(error, stack);
      return null;
    }
  }
}
