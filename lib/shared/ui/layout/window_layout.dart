// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:ui' show DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';

enum WindowWidth { compact, medium, expanded }

/// Границы окна или родительской панели в логических пикселях окна.
class WindowLayout {
  final MediaQueryData _media;
  final Rect bounds;
  final List<Rect> panes;

  factory WindowLayout(MediaQueryData media, {Rect? parent}) {
    final window = Offset.zero & media.size;
    final bounds = parent == null ? window : window.intersect(parent);
    if (bounds.isEmpty) {
      return WindowLayout._(media, Rect.zero, const []);
    }
    final dividers = media.displayFeatures.where(
      (feature) => switch (feature.type) {
        DisplayFeatureType.hinge =>
          !feature.bounds.isEmpty ||
              feature.state == DisplayFeatureState.postureHalfOpened,
        DisplayFeatureType.fold =>
          feature.state == DisplayFeatureState.postureHalfOpened,
        _ => false,
      },
    );
    // Сначала делим всё окно. Сгиб вне родителя не должен менять его границы.
    final panes = DisplayFeatureSubScreen.subScreensInBounds(
      window,
      dividers.map((feature) => feature.bounds),
    ).map(bounds.intersect).where((pane) => !pane.isEmpty);
    return WindowLayout._(media, bounds, List.unmodifiable(panes));
  }

  const WindowLayout._(this._media, this.bounds, this.panes);

  WindowLayout within(Rect area) =>
      WindowLayout(_media, parent: bounds.intersect(area));

  WindowWidth get widthClass => switch (bounds.width) {
    < 600 => WindowWidth.compact,
    < 840 => WindowWidth.medium,
    _ => WindowWidth.expanded,
  };

  bool get isShort => bounds.height < 480;

  bool get hasHorizontalFold =>
      panes.any((pane) => pane.height < bounds.height);

  /// Для одной колонки выбираем большую область. При равных размерах
  /// остаёмся слева или сверху.
  Rect get contentPane {
    if (panes.isEmpty) {
      return bounds;
    }
    return panes.reduce(_largerArea);
  }

  static Rect _largerArea(Rect a, Rect b) =>
      a.width * a.height >= b.width * b.height ? a : b;

  bool get hasSingleSideInset =>
      (_media.viewPadding.left > 0) != (_media.viewPadding.right > 0);

  /// Если точка попала на шарнир, выбираем ближайшую доступную область.
  Rect paneFor(Offset? point) {
    if (point == null || panes.length < 2) {
      return panes.firstOrNull ?? bounds;
    }
    var closest = panes.first;
    var distance = double.infinity;
    for (final pane in panes) {
      final nearest = Offset(
        point.dx.clamp(pane.left, pane.right),
        point.dy.clamp(pane.top, pane.bottom),
      );
      final candidate = (point - nearest).distanceSquared;
      if (candidate < distance) {
        closest = pane;
        distance = candidate;
      }
    }
    return closest;
  }

  Rect popupBounds(Offset point) {
    final area = contentBounds(paneFor(point));
    const margins = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    final inset = margins.deflateRect(area);
    return inset.isEmpty ? area : inset;
  }

  /// Свободная часть бокового отступа рядом с угловой системной областью.
  /// Обычного отступа без данных об области недостаточно для размещения кнопок.
  Rect? get freeSideArea {
    final padding = _media.viewPadding;
    final safe = contentBounds(bounds);
    if (safe.isEmpty || !hasSingleSideInset) {
      return null;
    }
    final strip = padding.right > 0
        ? Rect.fromLTRB(
            bounds.right - padding.right,
            safe.top,
            bounds.right,
            safe.bottom,
          )
        : Rect.fromLTRB(
            bounds.left,
            safe.top,
            bounds.left + padding.left,
            safe.bottom,
          );
    var free = strip;
    var hasCornerRegion = false;
    for (final feature in _media.displayFeatures) {
      final rect = feature.bounds;
      if (!strip.overlaps(rect)) {
        continue;
      }
      if (feature.type != DisplayFeatureType.cutout) {
        return null;
      }
      if ((rect.top <= bounds.top || rect.bottom >= bounds.bottom) &&
          rect.left <= strip.center.dx &&
          rect.right >= strip.center.dx) {
        hasCornerRegion = true;
      }
      if (free.overlaps(rect)) {
        free = _avoidCutout(free, rect);
      }
    }
    return hasCornerRegion && free.width == strip.width ? free : null;
  }

  /// Отступы от краёв всего окна до выбранной области.
  EdgeInsets insetsFor(Rect area) => EdgeInsets.fromLTRB(
    area.left,
    area.top,
    _media.size.width - area.right,
    _media.size.height - area.bottom,
  );

  /// Убирает только вырезы, которые не закрыты системными отступами.
  Rect avoidCutouts(Rect pane) {
    final safe = _media.viewPadding.deflateRect(Offset.zero & _media.size);
    var area = pane;
    for (final feature in _media.displayFeatures) {
      if (feature.type == DisplayFeatureType.cutout &&
          area.intersect(safe).overlaps(feature.bounds)) {
        area = _avoidCutout(area, feature.bounds);
      }
    }
    return area;
  }

  /// Свободная область панели. Для постоянной навигации клавиатуру игнорируем.
  Rect contentBounds(Rect pane, {bool avoidKeyboard = true}) {
    final insets = avoidKeyboard
        ? _media.padding + _media.viewInsets
        : _media.viewPadding;
    final area = avoidCutouts(pane)
        .intersect(insets.deflateRect(Offset.zero & _media.size));
    return area.isEmpty ? Rect.zero : area;
  }

  /// Оставляем самый большой прямоугольник рядом с вырезом камеры.
  static Rect _avoidCutout(Rect area, Rect cutout) {
    final overlap = area.intersect(cutout);
    return [
      Rect.fromLTRB(area.left, overlap.bottom, area.right, area.bottom),
      Rect.fromLTRB(area.left, area.top, area.right, overlap.top),
      Rect.fromLTRB(overlap.right, area.top, area.right, area.bottom),
      Rect.fromLTRB(area.left, area.top, overlap.left, area.bottom),
    ].reduce(_largerArea);
  }
}
