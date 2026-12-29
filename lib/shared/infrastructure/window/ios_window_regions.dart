// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:unn_mobile/shared/infrastructure/window/window_regions.dart';

abstract final class IosWindowRegions {
  static const _channel = EventChannel('unn_mobile/window_regions');

  static Stream<WindowRegions> watch() =>
      _channel.receiveBroadcastStream().map(fromMessage);

  static WindowRegions fromMessage(Object? data) {
    if (data case {'width': final num width, 'height': final num height}) {
      return WindowRegions(Size(width.toDouble(), height.toDouble()), [
        for (final rect in _rects(data['divisions']))
          DisplayFeature(
            bounds: rect,
            type: DisplayFeatureType.fold,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        for (final rect in _rects(data['occlusions']))
          DisplayFeature(
            bounds: rect,
            type: DisplayFeatureType.cutout,
            state: DisplayFeatureState.unknown,
          ),
      ]);
    }
    return WindowRegions(Size.zero, const []);
  }

  static Iterable<Rect> _rects(Object? value) sync* {
    if (value is! List<Object?>) {
      return;
    }
    for (final item in value) {
      if (item case [
        final num left,
        final num top,
        final num right,
        final num bottom,
      ]) {
        yield Rect.fromLTRB(
          left.toDouble(),
          top.toDouble(),
          right.toDouble(),
          bottom.toDouble(),
        );
      }
    }
  }
}
