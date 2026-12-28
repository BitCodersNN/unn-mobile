// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:unn_mobile/core/misc/haptic_utils.dart';
import 'package:unn_mobile/shared/ui/layout/overlay_anchor.dart';
import 'package:unn_mobile/ui/widgets/route_back_scope.dart';

typedef GradeDetailsCallback = void Function(
  BuildContext context,
  Object key,
  Widget details,
);

typedef GradeDetailsDismiss = Future<void> Function();

class GradeDetailsPopover extends StatefulWidget {
  final Widget Function(
    BuildContext,
    Object?,
    GradeDetailsCallback,
    GradeDetailsDismiss,
  )
  builder;

  final bool openBelow;

  const GradeDetailsPopover({
    required this.builder,
    this.openBelow = false,
    super.key,
  });

  @override
  State<GradeDetailsPopover> createState() => _GradeDetailsPopoverState();
}

class _GradeDetailsPopoverState extends State<GradeDetailsPopover>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _tapRegionGroup = Object();
  late final AnimationController _animation;
  Object? _selected;
  Widget? _details;
  OverlayAnchor? _anchor;
  VoidCallback? _unregisterBack;
  int _openVersion = 0;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    )..addStatusListener(_onAnimationStatus);
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) {
      _removeBackHandler();
      _portal.hide();
      setState(() {
        _selected = null;
        _anchor = null;
        _details = null;
      });
    }
  }

  void _removeBackHandler() {
    _unregisterBack?.call();
    _unregisterBack = null;
  }

  Future<void> _closeDetails() async {
    if (!_portal.isShowing || _animation.status == AnimationStatus.reverse) {
      return;
    }
    try {
      await _animation.reverse().orCancel;
    } on TickerCanceled {
      return;
    }
  }

  Future<void> _showDetails(
    BuildContext context,
    Object key,
    Widget details,
  ) async {
    final version = ++_openVersion;
    if (_selected == key && _animation.status != AnimationStatus.reverse) {
      await _closeDetails();
      return;
    }
    final source = OverlayAnchor.of(context, trackViewport: true);
    final initialAnchor = source?.rect;
    if (source == null || initialAnchor == null) {
      return;
    }
    final viewportBounds = source.viewport;
    if (widget.openBelow &&
        viewportBounds != null &&
        viewportBounds.bottom - initialAnchor.bottom < 120) {
      await _closeDetails();
      if (!mounted || !context.mounted || version != _openVersion) {
        return;
      }
      await Scrollable.ensureVisible(
        context,
        alignment: 0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOutCubic,
      );
      if (!mounted ||
          !context.mounted ||
          version != _openVersion ||
          source.rect == null) {
        return;
      }
    }
    triggerHaptic(HapticIntensity.selection);
    setState(() {
      _selected = key;
      _details = details;
      _anchor = source;
    });
    _unregisterBack ??= RootRouteBackScope.registerBranchOverlay(
      context,
      _closeDetails,
    );
    _portal.show();
    _animation.forward();
  }

  @override
  void dispose() {
    _removeBackHandler();
    _animation
      ..removeStatusListener(_onAnimationStatus)
      ..dispose();
    super.dispose();
  }

  Widget _buildDetails(BuildContext context) {
    final theme = Theme.of(context);
    return AnchoredRegion(
      anchor: _anchor!,
      onLost: _closeDetails,
      builder: (context, anchor, safeArea) => CustomSingleChildLayout(
        delegate: _GradeDetailsLayout(anchor: anchor, safeArea: safeArea),
        child: TapRegion(
          groupId: _tapRegionGroup,
          child: FadeTransition(
            opacity: _animation.drive(CurveTween(curve: Curves.easeInOutCubic)),
            child: Material(
              elevation: 4,
              shadowColor: Colors.black.withValues(alpha: 0.2),
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _details,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    overlayLocation: OverlayChildLocation.rootOverlay,
    controller: _portal,
    overlayChildBuilder: _buildDetails,
    child: TapRegion(
      groupId: _tapRegionGroup,
      onTapOutside: (_) => _closeDetails(),
      child: widget.builder(context, _selected, _showDetails, _closeDetails),
    ),
  );
}

class _GradeDetailsLayout extends SingleChildLayoutDelegate {
  final Rect anchor;
  final Rect safeArea;

  const _GradeDetailsLayout({required this.anchor, required this.safeArea});

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.min(280, math.max(0, safeArea.width)),
        maxHeight: math.max(
          0,
          math.max(
            anchor.top - safeArea.top - 4,
            safeArea.bottom - anchor.bottom - 4,
          ),
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final below = anchor.bottom + 4;
    final top = below + childSize.height <= safeArea.bottom
        ? below
        : anchor.top - childSize.height - 4;
    return Offset(
      (anchor.center.dx - childSize.width / 2).clamp(
        safeArea.left,
        math.max(safeArea.left, safeArea.right - childSize.width),
      ),
      top.clamp(
        safeArea.top,
        math.max(safeArea.top, safeArea.bottom - childSize.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_GradeDetailsLayout oldDelegate) =>
      anchor != oldDelegate.anchor || safeArea != oldDelegate.safeArea;
}
