// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

String pluralizeRu(
  int count, {
  required String one,
  required String few,
  required String many,
}) {
  final absCount = count.abs();
  final mod100 = absCount % 100;
  if (mod100 >= 11 && mod100 <= 14) {
    return many;
  }
  return switch (absCount % 10) {
    1 => one,
    2 || 3 || 4 => few,
    _ => many,
  };
}

String formatReactionsCount(int count) =>
    '$count ${pluralizeRu(count, one: 'реакция', few: 'реакции', many: 'реакций')}';
