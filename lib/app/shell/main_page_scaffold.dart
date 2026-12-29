// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/app/shell/navigation_placement.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';
import 'package:unn_mobile/shared/ui/layout/window_safe_area.dart';

class MainPageScaffold extends StatelessWidget {
  final Widget body;
  final Widget Function(Axis axis) navigationBuilder;

  const MainPageScaffold({
    required this.body,
    required this.navigationBuilder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final layout = WindowLayout(MediaQuery.of(context));
    final side =
        NavigationPlacement.forLayout(layout) == NavigationPlacement.side;
    final navigation = navigationBuilder(
      side ? Axis.vertical : Axis.horizontal,
    );

    // Ветка с навигаторами остаётся на месте при смене оси панели.
    return WindowSafeArea(
      layout: layout,
      bottomBarHeight: side ? null : NavigationPlacement.barHeight,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          if (side) navigation else const SizedBox.shrink(),
          Expanded(
            child: Scaffold(
              bottomNavigationBar: side ? null : _bottomBar(layout, navigation),
              body: body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(WindowLayout layout, Widget navigation) {
    final safe = layout.contentBounds(layout.bounds, avoidKeyboard: false);
    final pane = layout.within(safe).contentPane;
    return Padding(
      padding: EdgeInsets.only(
        left: pane.left - safe.left,
        right: safe.right - pane.right,
      ),
      child: navigation,
    );
  }
}
