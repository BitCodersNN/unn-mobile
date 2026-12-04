// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

final class Webinar {
  final int? id;
  final String discipline;
  final String title;
  final String comment;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> groups;
  final String employeeLogin;
  final String? urlStream;
  final String? urlRecord;

  const Webinar({
    required this.id,
    required this.discipline,
    required this.title,
    required this.comment,
    required this.startTime,
    required this.endTime,
    required this.groups,
    required this.employeeLogin,
    required this.urlStream,
    required this.urlRecord,
  });
}
