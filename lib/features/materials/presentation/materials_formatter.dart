// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/misc/file_helpers/size_converter.dart';
import 'package:unn_mobile/features/materials/domain/semester.dart';

extension SemesterPresentation on Semester {
  String get academicYear =>
      semester == 1 ? '$year–${year + 1}' : '${year - 1}–$year';

  String get semesterTitle => '$semester семестр';

  String get academicYearLabel => '$academicYear учебный год';

  String get fullLabel => '$academicYear год, $semester семестр';
}

String formatMaterialFileSize(int bytes) => SizeConverter().formatBytes(bytes);
