// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/profile/employee/preview_employee.dart';
import 'package:unn_mobile/core/models/profile/student/preview_student.dart';
import 'package:unn_mobile/features/people/domain/person_preview.dart';

StudentPreview mapStudentPreview(PreviewStudent student) => StudentPreview(
  userId: student.userId,
  fullname: student.fullname,
  photoSrc: student.photoSrc,
  eduGroup: student.baseEduInfo.eduGroup,
  faculty: student.baseEduInfo.faculty,
);

EmployeePreview mapEmployeePreview(PreviewEmployee employee) => EmployeePreview(
  userId: employee.userId,
  fullname: employee.fullname,
  photoSrc: employee.photoSrc,
  positions: List.unmodifiable([
    for (final profile in employee.profiles)
      EmployeePosition(
        jobTitle: profile.jobTitle,
        departments: List.unmodifiable([
          for (final department in profile.departments)
            DepartmentSummary(
              title: department.title,
              shortTitle: department.shortTitle,
            ),
        ]),
      ),
  ]),
);
