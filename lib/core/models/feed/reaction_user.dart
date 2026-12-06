// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:unn_mobile/core/models/feed/rating_list.dart';
import 'package:unn_mobile/core/models/profile/user_short_info.dart';

class ReactionUser {
  final UserShortInfo user;
  final ReactionType reaction;

  const ReactionUser({required this.user, required this.reaction});
}
