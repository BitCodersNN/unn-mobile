// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:ui';

/// Области экрана в логических координатах окна на момент измерения.
final class WindowRegions {
  final Size _size;
  final List<DisplayFeature> _features;

  WindowRegions(this._size, Iterable<DisplayFeature> features)
    : _features = List.unmodifiable(features);

  /// При повороте Flutter и UIKit могут обновить размеры в разных кадрах.
  List<DisplayFeature> featuresFor(Size size, List<DisplayFeature> existing) {
    if (size != _size || _features.isEmpty) {
      return existing;
    }
    return {...existing, ..._features}.toList();
  }
}
