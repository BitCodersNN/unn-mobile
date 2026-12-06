// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/distance_learning/distance_course.dart'
    as legacy;
import 'package:unn_mobile/core/models/distance_learning/distance_file_data.dart'
    as legacy;
import 'package:unn_mobile/core/models/distance_learning/distance_link_data.dart'
    as legacy;
import 'package:unn_mobile/core/models/distance_learning/distance_material_data.dart'
    as legacy;
import 'package:unn_mobile/core/models/distance_learning/semester.dart'
    as legacy;
import 'package:unn_mobile/core/models/distance_learning/webinar.dart'
    as legacy;
import 'package:unn_mobile/features/materials/domain/semester.dart';
import 'package:unn_mobile/features/materials/domain/study_course.dart';
import 'package:unn_mobile/features/materials/domain/study_material.dart';
import 'package:unn_mobile/features/materials/domain/webinar.dart';

Semester mapDomainSemester(legacy.Semester semester) =>
    Semester(semester: semester.semester, year: semester.year);

legacy.Semester mapLegacySemester(Semester semester) =>
    legacy.Semester(semester: semester.semester, year: semester.year);

StudyMaterial mapStudyMaterial(legacy.DistanceMaterialData material) =>
    switch (material) {
      legacy.DistanceFileData() => StudyFile(
        id: material.id,
        name: material.name,
        sizeInBytes: material.sizeInBytes,
        downloadUrl: material.downloadUrl,
        comment: material.comment,
        dateTime: material.dateTime,
      ),
      legacy.DistanceLinkData() => StudyLink(
        link: material.link,
        comment: material.comment,
        dateTime: material.dateTime,
      ),
      _ => throw UnsupportedError('Unsupported DistanceMaterialData subtype'),
    };

StudyCourse mapStudyCourse(legacy.DistanceCourse course) => StudyCourse(
  semester: mapDomainSemester(course.semester),
  discipline: course.discipline,
  employeeLogin: course.employeeLogin,
  groups: List.unmodifiable(course.groups),
  materials: List.unmodifiable(course.materials.map(mapStudyMaterial)),
);

Webinar mapWebinar(legacy.Webinar webinar) => Webinar(
  id: webinar.id,
  discipline: webinar.discipline,
  title: webinar.title,
  comment: webinar.comment,
  startTime: webinar.dateTimeRange.start,
  endTime: webinar.dateTimeRange.end,
  groups: List.unmodifiable(webinar.groups),
  employeeLogin: webinar.employeeLogin,
  urlStream: webinar.urlStream,
  urlRecord: webinar.urlRecord,
);
