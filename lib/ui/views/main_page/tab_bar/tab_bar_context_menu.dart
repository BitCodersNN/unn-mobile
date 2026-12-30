// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:async';
import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unn_mobile/ui/views/main_page/main_page_route_data.dart';
import 'package:unn_mobile/ui/views/main_page/tab_bar/tab_bar_context_menu_session.dart';
import 'package:unn_mobile/ui/views/main_page/tab_bar/tab_bar_drag_feedback.dart';
import 'package:unn_mobile/ui/views/main_page/tab_bar/tab_bar_gesture_detector.dart';
import 'package:unn_mobile/ui/views/main_page/tab_bar/tab_bar_item_content.dart';
import 'package:unn_mobile/ui/widgets/route_back_scope.dart';

Future<TabBarContextMenuResult?> showTabBarContextMenu(
  BuildContext context, {
  required TabBarContextMenuSession session,
  required List<MainPageRouteData> routes,
  required Future<bool> Function(List<String> paths) onReorder,
}) {
  final completion = Completer<TabBarContextMenuResult?>();
  final overlay = Navigator.of(context, rootNavigator: true).overlay!;
  final themes = InheritedTheme.capture(from: context, to: overlay.context);
  late final OverlayEntry entry;
  final unregisterBack = RootRouteBackScope.registerRootOverlay(
    context,
    session.cancel,
  );
  TabBarContextMenuResult? dismissedResult;
  bool removed = false;
  void removeOverlay() {
    if (removed) {
      return;
    }
    removed = true;
    unregisterBack();
    entry
      ..remove()
      ..dispose();
  }

  entry = OverlayEntry(
    builder: (_) => themes.wrap(
      _TabBarContextMenu(
        session: session,
        routes: routes,
        onReorder: onReorder,
        onDismiss: (result) {
          dismissedResult = result;
          removeOverlay();
        },
        onClosed: () {
          removeOverlay();
          completion.complete(dismissedResult);
        },
      ),
    ),
  );
  overlay.insert(entry);
  return completion.future;
}

class _TabBarContextMenu extends StatefulWidget {
  final TabBarContextMenuSession session;
  final List<MainPageRouteData> routes;
  final Future<bool> Function(List<String> paths) onReorder;
  final ValueChanged<TabBarContextMenuResult?> onDismiss;
  final VoidCallback onClosed;

  const _TabBarContextMenu({
    required this.session,
    required this.routes,
    required this.onReorder,
    required this.onDismiss,
    required this.onClosed,
  });

  @override
  State<_TabBarContextMenu> createState() => _TabBarContextMenuState();
}

class _TabBarContextMenuState extends State<_TabBarContextMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  bool _closing = false;
  TabBarContextMenuSession get session => widget.session;
  late final Map<String, MainPageRouteData> _routesByPath;

  @override
  void initState() {
    super.initState();
    _routesByPath = {for (final route in widget.routes) route.pagePath: route};
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    )..forward();
    session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    session.removeListener(_onSessionChanged);
    _animation.dispose();
    super.dispose();
    widget.onClosed();
  }

  void _onSessionChanged() {
    if (session.closeRequested) {
      _dismiss(session.result);
    }
  }

  Future<void> _dismiss(TabBarContextMenuResult? result) async {
    if (_closing) {
      return;
    }
    setState(() => _closing = true);
    final accepted =
        result == null ||
        listEquals(result.paths, session.originalPaths) ||
        await widget.onReorder(result.paths);
    if (!mounted) {
      return;
    }
    if (result == null || !accepted) {
      session.restoreOrder();
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return;
    }
    try {
      await _animation.reverse().orCancel;
    } on TickerCanceled {
      return;
    }
    if (mounted) {
      widget.onDismiss(accepted ? result : null);
    }
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: BlockSemantics(
      child: ListenableBuilder(
        listenable: Listenable.merge([_animation, session]),
        builder: (context, _) => _buildMenu(context),
      ),
    ),
  );

  Widget _buildMenu(BuildContext context) {
    final theme = Theme.of(context);
    final progress = Curves.easeOutCubic.transform(_animation.value);
    final menuWidth = (MediaQuery.sizeOf(context).width - 32).clamp(0.0, 280.0);
    final left =
        (session.leftFor(session.heldPath) + session.itemWidth - menuWidth)
            .clamp(16.0, MediaQuery.sizeOf(context).width - menuWidth - 16);
    final background = theme.colorScheme.surfaceContainerHigh;
    return Material(
      type: MaterialType.transparency,
      child: IgnorePointer(
        ignoring: _closing,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: session.barRect.top,
              child: ClipRect(
                key: const ValueKey('tab-bar-blurred-content'),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 5 * progress,
                    sigmaY: 5 * progress,
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _dismiss(null),
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: 0.2 * progress),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: session.barRect,
              child: ColoredBox(color: theme.colorScheme.surface),
            ),
            for (final path in session.paths.where(
              (path) => !session.isDragging || path != session.heldPath,
            ))
              _tab(context, path, progress),
            if (session.isDragging) _tab(context, session.heldPath, progress),
            Positioned(
              left: left,
              top: session.barRect.top - 96,
              width: menuWidth,
              height: 80,
              child: IgnorePointer(
                ignoring: _closing || session.isDragging,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 120),
                  opacity: _closing || session.isDragging ? 0 : progress,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: ColoredBox(
                      color: background,
                      child: CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        onPressed: () => _dismiss(
                          TabBarContextMenuResult(
                            paths: session.paths,
                            customize: true,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Настроить нижнее меню',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Icon(
                              CupertinoIcons.gear,
                              color: theme.colorScheme.onSurface,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, String path, double progress) {
    final theme = Theme.of(context);
    final route = _routesByPath[path]!;
    final dragging = session.isDragging && session.heldPath == path;
    final selected = path == session.selectedPath;
    final held = session.heldPath == path;
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return AnimatedPositioned(
      key: ValueKey('context-tab-$path'),
      duration: dragging ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      left: dragging ? session.draggedLeft : session.leftFor(path),
      top: session.contentRect.top - (dragging ? 8 : 0),
      width: session.itemWidth,
      height: session.contentRect.height,
      child: TabBarGestureDetector(
        onTap: () => _dismiss(
          TabBarContextMenuResult(paths: session.paths, destinationPath: path),
        ),
        onHoldStart: (pointer) => session.begin(path, pointer),
        onHoldMove: session.move,
        onHoldEnd: session.end,
        child: TabBarDragFeedback(
          dragging: dragging,
          backgroundColor: held
              ? TabBarDragFeedback.highlightColor(context, opacity: progress)
              : Colors.transparent,
          child: Center(
            child: TabBarItemContent(
              icon: selected ? route.selectedIcon : route.unselectedIcon,
              label: route.pageTitle,
              color: color,
              labelStyle: CupertinoTheme.of(context).textTheme.tabLabelTextStyle
                  .copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
