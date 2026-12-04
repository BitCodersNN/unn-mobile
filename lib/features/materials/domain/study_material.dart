// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

sealed class StudyMaterial {
  final String comment;
  final DateTime dateTime;

  const StudyMaterial({required this.comment, required this.dateTime});
}

final class StudyFile extends StudyMaterial {
  final int id;
  final String name;
  final int sizeInBytes;
  final String downloadUrl;

  const StudyFile({
    required this.id,
    required this.name,
    required this.sizeInBytes,
    required this.downloadUrl,
    required super.comment,
    required super.dateTime,
  });
}

final class StudyLink extends StudyMaterial {
  final String link;

  const StudyLink({
    required this.link,
    required super.comment,
    required super.dateTime,
  });
}
