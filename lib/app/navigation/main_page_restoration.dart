// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/services.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';

/// Состояние главного экрана в пределах одной задачи Android.
class MainPageRestoration {
  static const _owner = 'main.user';
  static const _destination = 'main.destination';
  static const _weekStart = 'main.schedule.monday';

  final RestorationBucket? _bucket;
  final int? Function() _currentUserId;

  MainPageRestoration(this._bucket, this._currentUserId);

  bool get _sameUser {
    final id = _currentUserId();
    return id != null && id == _bucket?.read<int>(_owner);
  }

  String? get destination =>
      _sameUser ? _bucket?.read<String>(_destination) : null;

  DateTime? get weekStart {
    final millis = _sameUser ? _bucket?.read<int>(_weekStart) : null;
    return millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  void rememberLocation(Uri uri) {
    if (_bucket == null || uri.path == loadingPageRoute) {
      return;
    }
    final path = mainPageDestinationPath(uri);
    final id = _currentUserId();
    if (path == null || id == null) {
      _bucket.remove<int>(_owner);
      _bucket.remove<String>(_destination);
      resetWeek();
      return;
    }
    if (!_sameUser) {
      resetWeek();
    }
    _bucket.write(_owner, id);
    _bucket.write(_destination, path);
  }

  void rememberWeek(DateTime monday) {
    if (_sameUser) {
      _bucket?.write(_weekStart, monday.millisecondsSinceEpoch);
    }
  }

  void resetWeek() => _bucket?.remove<int>(_weekStart);
}
