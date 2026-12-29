// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

class TabBarLabelLayout extends StatelessWidget {
  static const labelHeight = 14.0;
  static const horizontalLabelPadding = 4.0;

  final List<String> labels;
  final Axis axis;
  final double itemHorizontalPadding;
  final Widget child;

  const TabBarLabelLayout({
    required this.labels,
    required this.child,
    this.axis = Axis.horizontal,
    this.itemHorizontalPadding = 0,
    super.key,
  });

  int get _lines => axis == Axis.vertical ? 2 : 1;

  static ({TextStyle style, TextScaler scaler, int lines})? maybeOf(
    BuildContext context,
  ) {
    final theme = context
        .dependOnInheritedWidgetOfExactType<_TabBarLabelTheme>();
    return theme == null
        ? null
        : (style: theme.style, scaler: theme.scaler, lines: theme.lines);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scaler = MediaQuery.textScalerOf(context);
      final base = CupertinoTheme.of(context).textTheme.tabLabelTextStyle;
      final style = MediaQuery.boldTextOf(context)
          ? base.copyWith(fontWeight: FontWeight.bold)
          : base;
      final columns = axis == Axis.vertical ? 1 : math.max(1, labels.length);
      final width =
          constraints.maxWidth / columns -
          2 * (horizontalLabelPadding + itemHorizontalPadding);
      return _TabBarLabelTheme(
        lines: _lines,
        style: style.copyWith(
          fontSize: _fitFontSize(context, style, scaler, math.max(0, width)),
        ),
        scaler: scaler,
        child: child,
      );
    },
  );

  double _fitFontSize(
    BuildContext context,
    TextStyle style,
    TextScaler scaler,
    double width,
  ) {
    final maximum =
        style.fontSize ??
        const CupertinoTextThemeData().tabLabelTextStyle.fontSize!;
    if (labels.isEmpty) {
      return maximum;
    }
    final painters = [
      for (final label in labels)
        TextPainter(
          text: TextSpan(text: label),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          locale: Localizations.maybeLocaleOf(context),
          maxLines: _lines,
        ),
    ];
    bool fits(double size) {
      for (int index = 0; index < painters.length; index++) {
        final painter = painters[index]
          ..text = TextSpan(
            text: labels[index],
            style: style.copyWith(fontSize: size),
          )
          ..layout(maxWidth: width);
        if (painter.didExceedMaxLines ||
            painter.height > labelHeight * _lines) {
          return false;
        }
      }
      return true;
    }

    try {
      if (fits(maximum)) {
        return maximum;
      }
      double lower = 0;
      double upper = maximum;
      for (int step = 0; step < 12; step++) {
        final middle = (lower + upper) / 2;
        if (fits(middle)) {
          lower = middle;
        } else {
          upper = middle;
        }
      }
      return lower;
    } finally {
      for (final painter in painters) {
        painter.dispose();
      }
    }
  }
}

class _TabBarLabelTheme extends InheritedTheme {
  final TextStyle style;
  final TextScaler scaler;
  final int lines;

  const _TabBarLabelTheme({
    required this.style,
    required this.scaler,
    required this.lines,
    required super.child,
  });

  @override
  bool updateShouldNotify(_TabBarLabelTheme oldWidget) =>
      style != oldWidget.style ||
      scaler != oldWidget.scaler ||
      lines != oldWidget.lines;

  @override
  Widget wrap(BuildContext context, Widget child) => _TabBarLabelTheme(
    style: style,
    scaler: scaler,
    lines: lines,
    child: child,
  );
}
