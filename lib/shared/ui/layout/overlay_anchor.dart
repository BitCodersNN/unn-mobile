// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/widgets.dart';
import 'package:unn_mobile/shared/ui/layout/window_layout.dart';

/// Положение элемента в координатах корневого навигатора.
class OverlayAnchor {
  final RenderBox _source;
  final RenderBox _overlay;
  final RenderBox? _viewport;

  const OverlayAnchor._(this._source, this._overlay, this._viewport);

  static OverlayAnchor? of(BuildContext context, {bool trackViewport = false}) {
    final source = context.findRenderObject();
    final overlay = Navigator.of(
      context,
      rootNavigator: true,
    ).overlay?.context.findRenderObject();
    if (source is! RenderBox || overlay is! RenderBox) {
      return null;
    }
    final viewport = trackViewport
        ? Scrollable.maybeOf(context)?.context.findRenderObject()
        : null;
    return OverlayAnchor._(
      source,
      overlay,
      viewport is RenderBox ? viewport : null,
    );
  }

  static Offset? centerOf(BuildContext context) => of(context)?.rect?.center;

  Rect? _bounds(RenderBox? box) {
    if (box == null ||
        !box.attached ||
        !_overlay.attached ||
        !box.hasSize ||
        box.size.isEmpty) {
      return null;
    }
    final bounds = MatrixUtils.transformRect(
      box.getTransformTo(_overlay),
      Offset.zero & box.size,
    );
    return bounds.isFinite && !bounds.isEmpty ? bounds : null;
  }

  Rect? get rect => _bounds(_source);
  Rect? get viewport => _bounds(_viewport);
}

/// Следит за источником, пока открыто кратковременное меню.
class AnchoredRegion extends StatefulWidget {
  final OverlayAnchor anchor;
  final Widget Function(BuildContext, Rect source, Rect available) builder;
  final VoidCallback? onLost;

  const AnchoredRegion({
    required this.anchor,
    required this.builder,
    this.onLost,
    super.key,
  });

  @override
  State<AnchoredRegion> createState() => _AnchoredRegionState();
}

class _AnchoredRegionState extends State<AnchoredRegion> {
  Rect? _source;
  Rect? _viewport;

  @override
  void initState() {
    super.initState();
    _readAnchor();
    WidgetsBinding.instance.addPostFrameCallback(_track);
  }

  void _readAnchor() {
    _source = widget.anchor.rect;
    _viewport = widget.anchor.viewport;
  }

  @override
  void didUpdateWidget(AnchoredRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.anchor != oldWidget.anchor) {
      _readAnchor();
    }
  }

  void _track(Duration _) {
    if (!mounted) {
      return;
    }
    final previous = _source;
    final viewport = _viewport;
    _readAnchor();
    final source = _source;
    if (source == null ||
        !source.overlaps(Offset.zero & MediaQuery.sizeOf(context)) ||
        (_viewport != null && !source.overlaps(_viewport!))) {
      if (widget.onLost != null) {
        widget.onLost!();
        return;
      }
      if (ModalRoute.isCurrentOf(context) == true) {
        Navigator.of(context).pop();
        return;
      }
    } else if (previous != source || viewport != _viewport) {
      setState(() {});
    }
    // Не инициирует новые кадры, только проверяет геометрию после отрисовки.
    WidgetsBinding.instance.addPostFrameCallback(_track);
  }

  @override
  Widget build(BuildContext context) {
    final source = _source;
    if (source == null) {
      return const SizedBox.shrink();
    }
    final bounds = WindowLayout(MediaQuery.of(context))
        .popupBounds(source.center);
    final available = _viewport == null
        ? bounds
        : bounds.intersect(_viewport!.deflate(8));
    return widget.builder(
      context,
      source,
      available.isEmpty ? bounds : available,
    );
  }
}
