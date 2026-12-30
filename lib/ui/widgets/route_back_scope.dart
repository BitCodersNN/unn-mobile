// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:material_ui/material_ui.dart';
import 'package:unn_mobile/ui/widgets/route_pop_blocker.dart';

class RootRouteTransitions extends NavigatorObserver with ChangeNotifier {
  int _closingRoutes = 0;
  bool _disposed = false;

  bool get isClosing => _closingRoutes != 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is TransitionRoute && route.settings is! Page) {
      _closingRoutes++;
      notifyListeners();
      route.completed.then((_) {
        if (!_disposed) {
          _closingRoutes--;
          notifyListeners();
        }
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class RootRouteBackScope extends StatefulWidget {
  final RootRouteTransitions transitions;
  final Widget child;

  const RootRouteBackScope({
    required this.transitions,
    required this.child,
    super.key,
  });

  static VoidCallback registerRootOverlay(
    BuildContext context,
    VoidCallback onDismiss,
  ) {
    final scope = context.getInheritedWidgetOfExactType<_RootBackState>();
    return scope?.owner._registerRootOverlay(onDismiss) ??
        registerRouteOverlayBack(context, onDismiss);
  }

  static VoidCallback registerBranchOverlay(
    BuildContext context,
    VoidCallback onDismiss,
  ) => registerRouteOverlayBack(context, () {
    final shell = context.getInheritedWidgetOfExactType<_RootBackState>();
    if (shell == null || (!shell.isCovered && !shell.hasOverlay)) {
      onDismiss();
    }
  });

  @override
  State<RootRouteBackScope> createState() => _RootRouteBackScopeState();
}

class _RootRouteBackScopeState extends State<RootRouteBackScope> {
  final _overlays = <VoidCallback>[];

  VoidCallback _registerRootOverlay(VoidCallback onDismiss) {
    setState(() => _overlays.add(onDismiss));
    return () {
      if (mounted) {
        setState(() => _overlays.remove(onDismiss));
      }
    };
  }

  void _dismissOverlay() => _overlays.lastOrNull?.call();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.transitions,
    child: widget.child,
    builder: (context, child) {
      final routeIsCurrent = ModalRoute.isCurrentOf(context) != false;
      final isCovered = !routeIsCurrent || widget.transitions.isClosing;
      final hasOverlay = _overlays.isNotEmpty;
      return BackButtonListener(
        onBackButtonPressed: () async {
          if (widget.transitions.isClosing) {
            return true;
          }
          if (!routeIsCurrent || _overlays.isEmpty) {
            return false;
          }
          _dismissOverlay();
          return true;
        },
        child: PopScope<Object?>(
          canPop: !isCovered && !hasOverlay,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !isCovered) {
              _dismissOverlay();
            }
          },
          child: _RootBackState(
            owner: this,
            isCovered: isCovered,
            hasOverlay: hasOverlay,
            child: child!,
          ),
        ),
      );
    },
  );
}

class ShellBranchBackScope extends StatelessWidget {
  final Widget child;

  const ShellBranchBackScope({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final shell = context.dependOnInheritedWidgetOfExactType<_RootBackState>();
    if (shell == null) {
      return child;
    }
    return PopScope<Object?>(
      canPop: !shell.isCovered && !shell.hasOverlay,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !shell.isCovered) {
          shell.owner._dismissOverlay();
        }
      },
      child: child,
    );
  }
}

class _RootBackState extends InheritedWidget {
  final _RootRouteBackScopeState owner;
  final bool isCovered;
  final bool hasOverlay;

  const _RootBackState({
    required this.owner,
    required this.isCovered,
    required this.hasOverlay,
    required super.child,
  });

  @override
  bool updateShouldNotify(_RootBackState oldWidget) =>
      isCovered != oldWidget.isCovered || hasOverlay != oldWidget.hasOverlay;
}
