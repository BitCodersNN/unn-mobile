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
    final placement = NavigationPlacement.forLayout(layout);
    final navigation = navigationBuilder(placement.axis);

    // Ветка с навигаторами остаётся на месте при смене оси панели.
    return WindowSafeArea(
      layout: layout,
      bottomBarHeight: placement.isSide ? null : NavigationPlacement.barHeight,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          if (placement.isSide) navigation else const SizedBox.shrink(),
          Expanded(
            child: Scaffold(
              bottomNavigationBar: placement.isSide
                  ? null
                  : Padding(padding: placement.padding, child: navigation),
              body: body,
            ),
          ),
        ],
      ),
    );
  }
}
