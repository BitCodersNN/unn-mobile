// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/features/people/domain/person_preview.dart';

class PeopleSearchResult {
  final List<PersonPreview> items;
  final int total;

  const PeopleSearchResult({required this.items, required this.total});
}
