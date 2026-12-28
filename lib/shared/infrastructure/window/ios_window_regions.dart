// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:ui';

import 'package:flutter/services.dart';

/// Активные области UIKit в логических координатах окна.
class IosWindowRegions {
  static const _channel = EventChannel('unn_mobile/window_regions');

  final Size _size;
  final List<DisplayFeature> _features;

  factory IosWindowRegions.fromMessage(Map<Object?, Object?> data) {
    if (data case {'width': final num width, 'height': final num height}) {
      return IosWindowRegions._(Size(width.toDouble(), height.toDouble()), [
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
    return const IosWindowRegions._(Size.zero, []);
  }

  const IosWindowRegions._(this._size, this._features);

  static Stream<IosWindowRegions> watch() => _channel
      .receiveBroadcastStream()
      .cast<Map<Object?, Object?>>()
      .map(IosWindowRegions.fromMessage);

  /// При повороте Flutter и UIKit могут обновить размеры в разных кадрах.
  List<DisplayFeature> featuresFor(Size size, List<DisplayFeature> existing) {
    if (size != _size || _features.isEmpty) {
      return existing;
    }
    return {...existing, ..._features}.toList();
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
