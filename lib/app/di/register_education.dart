// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/host_type.dart';
import 'package:unn_mobile/core/providers/implementations/grade_book/mark_by_subject_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/grade_book/mark_by_subject_provider.dart';
import 'package:unn_mobile/core/services/implementations/certificate/certificate_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/certificate/certificate_path_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/certificate/certificate_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/distance_course_semester_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/distance_course_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/distance_learning_downloader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/session_checker_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/distance_learning/webinar_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/grade_book/curriculum_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/grade_book/grade_book_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificate_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificate_path_service.dart';
import 'package:unn_mobile/core/services/interfaces/certificate/certificates_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_semester_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_course_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/distance_learning_downloader_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/session_checker_service.dart';
import 'package:unn_mobile/core/services/interfaces/distance_learning/webinar_service.dart';
import 'package:unn_mobile/core/services/interfaces/grade_book/curriculum_service.dart';
import 'package:unn_mobile/core/services/interfaces/grade_book/grade_book_service.dart';

void registerEducation(
  Injector injector,
  ApiHelper Function(HostType) getApiHelper,
) {
  final get = injector.get;

  injector
    ..registerSingleton<CurriculumService>(
      () => CurriculumServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<GradeBookService>(
      () => GradeBookServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MarkBySubjectProvider>(
      () => MarkBySubjectProviderImpl(
        get<StorageService>(),
        get<LoggerService>(),
      ),
    )
    ..registerSingleton<CertificatesService>(
      () => CertificatesServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<CertificatePathService>(
      () => CertificatePathServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<CertificateDownloaderService>(
      () => CertificateDownloaderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<DistanceCourseSemesterService>(
      () => DistanceCourseSemesterServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<DistanceCourseService>(
      () => DistanceCourseServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<WebinarService>(
      () => WebinarServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<DistanceLearningDownloaderService>(
      () => DistanceLearningDownloaderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    )
    ..registerSingleton<SessionCheckerService>(
      () => SessionCheckerServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnSource),
      ),
    );
}
