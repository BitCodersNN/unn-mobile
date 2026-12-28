// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unn_mobile/app/navigation/main_page_route_configuration.dart';
import 'package:unn_mobile/app/navigation/main_page_route_data.dart';
import 'package:unn_mobile/app/navigation/route_paths.dart';
import 'package:unn_mobile/app/shell/navigation_placement.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_context_menu.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_context_menu_session.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_customization_sheet.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_gesture_detector.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_item_content.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_label_layout.dart';
import 'package:unn_mobile/app/shell/tab_bar/tab_bar_preferences.dart';
import 'package:unn_mobile/core/misc/haptic_utils.dart';

class MainPageNavigationBar extends StatefulWidget {
  final Axis axis;
  final ValueChanged<MainPageRouteData>? onDestinationSelected;
  final MainPageRouteConfiguration configuration;
  final TabBarPathsSaver savePaths;

  static const navbarHeight = 60.0;

  const MainPageNavigationBar({
    required this.axis,
    required this.configuration,
    required this.savePaths,
    super.key,
    this.onDestinationSelected,
  });

  @override
  State<MainPageNavigationBar> createState() => _MainPageNavigationBarState();

  static int getSelectedBarIndex(BuildContext context, List<String> paths) {
    final destination = mainPageDestinationPath(GoRouterState.of(context).uri);
    final index = destination == null ? -1 : paths.indexOf(destination);
    return index < 0 ? paths.indexOf(MainPagePaths.more) : index;
  }
}

class _MainPageNavigationBarState extends State<MainPageNavigationBar> {
  final _barKey = GlobalKey();
  TabBarContextMenuSession? _session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paths = widget.configuration.paths;
    final visible = widget.configuration.tabs;
    final selected = MainPageNavigationBar.getSelectedBarIndex(context, paths);
    final labels = [for (final route in visible) route.pageTitle];
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: widget.axis == Axis.vertical
          ? _NavigationRail(
              key: _barKey,
              labels: labels,
              children: [
                for (final (index, route) in visible.indexed)
                  Semantics(
                    button: true,
                    selected: index == selected,
                    child: _tabButton(route, selected: index == selected),
                  ),
              ],
            )
          : TabBarLabelLayout(
              labels: labels,
              child: CupertinoTabBar(
                key: _barKey,
                height: MainPageNavigationBar.navbarHeight,
                backgroundColor: theme.colorScheme.surface,
                activeColor: theme.colorScheme.primary,
                inactiveColor: theme.colorScheme.onSurfaceVariant,
                iconSize: 24,
                currentIndex: selected,
                onTap: (index) =>
                    widget.onDestinationSelected?.call(visible[index]),
                items: [
                  for (final route in visible)
                    BottomNavigationBarItem(
                      icon: _tabButton(route, selected: false),
                      activeIcon: _tabButton(route, selected: true),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _tabButton(MainPageRouteData route, {required bool selected}) =>
      Builder(
        builder: (context) => TabBarGestureDetector(
          onTap: () => widget.onDestinationSelected?.call(route),
          onHoldStart: (pointer) => _showCustomizationMenu(
            context,
            route,
            widget.configuration.paths,
            pointer,
          ),
          onHoldMove: (pointer) => _session?.move(pointer),
          onHoldEnd: () => _session?.end(),
          child: SizedBox.expand(
            child: Center(
              child: TabBarItemContent(
                icon: selected ? route.selectedIcon : route.unselectedIcon,
                label: route.pageTitle,
                highlightIcon: selected && widget.axis == Axis.vertical,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );

  Future<void> _showCustomizationMenu(
    BuildContext context,
    MainPageRouteData route,
    List<String> paths,
    Offset pointerOrigin,
  ) async {
    if (_session != null) {
      return;
    }
    final overlay =
        Navigator.of(
              context,
              rootNavigator: true,
            ).overlay!.context.findRenderObject()!
            as RenderBox;
    final anchor = context.findRenderObject()! as RenderBox;
    final bar = _barKey.currentContext!.findRenderObject()! as RenderBox;
    final session = TabBarContextMenuSession(
      axis: widget.axis,
      paths: paths,
      barRect: bar.localToGlobal(Offset.zero, ancestor: overlay) & bar.size,
      anchor:
          anchor.localToGlobal(Offset.zero, ancestor: overlay) & anchor.size,
      heldPath: route.pagePath,
      selectedPath:
          paths[MainPageNavigationBar.getSelectedBarIndex(context, paths)],
      pointerOrigin: pointerOrigin,
      textDirection: Directionality.of(context),
    );
    _session = session;
    triggerHaptic(HapticIntensity.medium);
    try {
      final result = await showTabBarContextMenu(
        context,
        session: session,
        routes: widget.configuration.destinations,
        onReorder: _saveOrder,
      );
      if (result == null) {
        return;
      }
      if (!context.mounted) {
        return;
      }
      if (result.destinationPath != null) {
        widget.onDestinationSelected?.call(
          widget.configuration.destinations.firstWhere(
            (destination) => destination.pagePath == result.destinationPath,
          ),
        );
      }
      if (result.customize) {
        await showTabBarCustomizationSheet(
          context,
          routes: widget.configuration.destinations,
          selectedPath: session.heldPath,
          initialPaths: widget.configuration.paths,
          savePaths: widget.savePaths,
        );
      }
    } finally {
      _session = null;
      session.dispose();
    }
  }

  Future<bool> _saveOrder(List<String> paths) async {
    try {
      await widget.savePaths(paths);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось сохранить порядок вкладок')),
        );
      }
      return false;
    }
    return true;
  }
}

class _NavigationRail extends StatelessWidget {
  final List<String> labels;
  final List<Widget> children;

  const _NavigationRail({
    required this.labels,
    required this.children,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.outlineVariant)),
      ),
      child: SizedBox(
        width: NavigationPlacement.railWidth,
        child: Center(
          child: SizedBox(
            height: 80.0 * children.length,
            child: TabBarLabelLayout(
              axis: Axis.vertical,
              labels: labels,
              child: Column(
                children: [
                  for (final child in children) Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
