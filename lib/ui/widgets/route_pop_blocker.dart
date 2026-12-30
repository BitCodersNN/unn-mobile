// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';

import 'package:material_ui/material_ui.dart';

class _RoutePopBlocker implements PopEntry<Object?> {
  final VoidCallback? onBlockedPop;

  _RoutePopBlocker({this.onBlockedPop});

  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier<bool>(false);

  @override
  void onPopInvoked(bool didPop) {}

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (!didPop) {
      onBlockedPop?.call();
    }
  }

  void dispose() => canPopNotifier.dispose();
}

VoidCallback registerRouteOverlayBack(
  BuildContext context,
  VoidCallback onDismiss,
) {
  final route = ModalRoute.of(context);
  if (route == null) {
    return () {};
  }
  bool isRegistered = true;
  void dismissIfRegistered() {
    scheduleMicrotask(() {
      if (isRegistered) {
        onDismiss();
      }
    });
  }

  final blocker = _RoutePopBlocker(onBlockedPop: dismissIfRegistered);
  final history = LocalHistoryEntry(
    impliesAppBarDismissal: false,
    onRemove: dismissIfRegistered,
  );
  route
    ..registerPopEntry(blocker)
    ..addLocalHistoryEntry(history);
  return () {
    if (!isRegistered) {
      return;
    }
    isRegistered = false;
    history.remove();
    route.unregisterPopEntry(blocker);
    blocker.dispose();
  };
}

Future<T> runWithBlockedRoutePop<T>(
  BuildContext context,
  Future<T> Function() action,
) async {
  final enclosingRoute = ModalRoute.of(context);
  final shellRoute = ModalRoute.of(Navigator.of(context).context);
  final popBlocker = _RoutePopBlocker();
  enclosingRoute?.registerPopEntry(popBlocker);
  if (shellRoute != enclosingRoute) {
    shellRoute?.registerPopEntry(popBlocker);
  }
  try {
    return await action();
  } finally {
    if (shellRoute != enclosingRoute) {
      shellRoute?.unregisterPopEntry(popBlocker);
    }
    enclosingRoute?.unregisterPopEntry(popBlocker);
    popBlocker.dispose();
  }
}
