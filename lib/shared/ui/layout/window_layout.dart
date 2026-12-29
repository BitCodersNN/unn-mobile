// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:ui' show DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';

enum WindowWidth { compact, medium, expanded }

/// Границы окна или родительской панели в логических пикселях окна.
class WindowLayout {
  final MediaQueryData media;
  final Rect bounds;
  final List<Rect> panes;

  factory WindowLayout(MediaQueryData media) {
    final window = Offset.zero & media.size;
    if (window.isEmpty) {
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
    var panes = [window];
    for (final divider in dividers) {
      // Flutter делит прямоугольник по всей длине сгиба. Параллельный
      // шарнир за пределами панели не должен расширять её до своего края.
      panes = [
        for (final pane in panes)
          if (pane.overlaps(divider.bounds))
            ...DisplayFeatureSubScreen.subScreensInBounds(pane, [
              divider.bounds,
            ])
          else
            pane,
      ];
    }
    return WindowLayout._(media, window, List.unmodifiable(panes));
  }

  const WindowLayout._(this.media, this.bounds, this.panes);

  WindowLayout within(Rect area) {
    final clipped = bounds.intersect(area);
    if (clipped == bounds) {
      return this;
    }
    if (clipped.isEmpty) {
      return WindowLayout._(media, Rect.zero, const []);
    }
    return WindowLayout._(
      media,
      clipped,
      List.unmodifiable(
        panes.map(clipped.intersect).where((pane) => !pane.isEmpty),
      ),
    );
  }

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
      (media.viewPadding.left > 0) != (media.viewPadding.right > 0);

  /// Если точка попала на шарнир, выбираем ближайшую доступную область.
  Rect paneFor(Offset? point, {bool avoidKeyboard = false}) {
    if (panes.length < 2) {
      return contentPane;
    }
    final candidates = avoidKeyboard
        ? panes.where((pane) => !contentBounds(pane).isEmpty).toList()
        : panes;
    if (candidates.isEmpty) {
      return contentPane;
    }
    if (point == null) {
      return candidates.reduce(_largerArea);
    }
    var closest = candidates.first;
    var distance = double.infinity;
    for (final pane in candidates) {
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
    final area = contentBounds(paneFor(point, avoidKeyboard: true));
    const margins = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    final inset = margins.deflateRect(area);
    return inset.isEmpty ? area : inset;
  }

  /// Свободная часть бокового отступа рядом с угловой системной областью.
  /// Обычного отступа без данных об области недостаточно для размещения кнопок.
  Rect? get freeSideArea {
    final padding = media.viewPadding;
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
    for (final feature in media.displayFeatures) {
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

  /// Отступы внутри текущей области, в том числе после [within].
  EdgeInsets insetsFor(Rect area) => EdgeInsets.fromLTRB(
    area.left - bounds.left,
    area.top - bounds.top,
    bounds.right - area.right,
    bounds.bottom - area.bottom,
  );

  /// Убирает только вырезы, которые не закрыты системными отступами.
  Rect avoidCutouts(Rect pane) {
    final safe = media.viewPadding.deflateRect(Offset.zero & media.size);
    var area = pane;
    for (final feature in media.displayFeatures) {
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
        ? media.padding + media.viewInsets
        : media.viewPadding;
    final area = avoidCutouts(pane)
        .intersect(insets.deflateRect(Offset.zero & media.size));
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
