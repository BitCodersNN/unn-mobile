// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

enum UserSex {
  male,
  female,
  unknown;

  static UserSex fromCode(String? code) => switch (code) {
    'M' => UserSex.male,
    'F' => UserSex.female,
    _ => UserSex.unknown,
  };

  String? get displayName => switch (this) {
    UserSex.male => 'Мужской',
    UserSex.female => 'Женский',
    UserSex.unknown => null,
  };

  String get activityPrefix => switch (this) {
    UserSex.male => 'Был',
    UserSex.female => 'Была',
    UserSex.unknown => 'Был(а)',
  };
}
