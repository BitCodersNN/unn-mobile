// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:unn_mobile/core/misc/custom_types/bounded_int.dart';
import 'package:unn_mobile/core/misc/json/json_utils.dart';

class SemesterJsonKeys {
  static const String semester = 'semester';
  static const String year = 'year';
}

class Semester {
  final BoundedInt _semester;
  final BoundedInt _year;

  int get semester => _semester.value;
  int get year => _year.value;

  Semester({required int semester, required int year})
    : _semester = BoundedInt(
        value: semester,
        min: 1,
        max: 2,
        paramName: 'semester',
        errorMessage: 'Семестр должен быть 1 или 2',
      ),
      _year = BoundedInt(
        value: year,
        min: 2000,
        max: DateTime.now().year,
        paramName: 'year',
        errorMessage: 'Год должен быть от 2000 до ${DateTime.now().year}',
      );

  factory Semester.fromJson(JsonMap jsonMap) => Semester(
    semester: int.parse(jsonMap[SemesterJsonKeys.semester]! as String),
    year: int.parse(jsonMap[SemesterJsonKeys.year]! as String),
  );

  JsonMap toJson() => {
    SemesterJsonKeys.semester: semester.toString(),
    SemesterJsonKeys.year: year.toString(),
  };
}
