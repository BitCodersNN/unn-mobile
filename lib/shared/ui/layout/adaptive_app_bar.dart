// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:unn_mobile/shared/ui/layout/content_column.dart';
import 'package:unn_mobile/shared/ui/layout/window_safe_area.dart';

/// Выравнивает заголовок по содержимому страницы с учётом ширины её панели.
class AdaptiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final bool allowSideActions;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final double toolbarHeight;
  final BoxConstraints contentConstraints;

  const AdaptiveAppBar({
    required this.title,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.allowSideActions = true,
    this.actions = const [],
    this.bottom,
    this.toolbarHeight = kToolbarHeight,
    this.contentConstraints = const BoxConstraints(),
    super.key,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(toolbarHeight + (bottom?.preferredSize.height ?? 0));

  Widget? _leading(BuildContext context) {
    if (leading != null || !automaticallyImplyLeading) {
      return leading;
    }
    final route = ModalRoute.of(context);
    if (route == null || !route.impliesAppBarDismissal) {
      return null;
    }
    return route is PageRoute && route.fullscreenDialog
        ? const CloseButton()
        : const BackButton();
  }

  @override
  Widget build(BuildContext context) {
    final back = _leading(context);
    final controls = [?back, ...actions];
    final area = WindowSafeArea.freeSideAreaOf(context);
    final side = allowSideActions && area != null
        ? _SideActions(
            area: area,
            controls: controls,
            barHeight: WindowSafeArea.adjacentBarHeightOf(context),
          )
        : null;
    final useSide = side != null && side.fits;
    final inlineBack = useSide ? null : back;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gutter = math.max(0.0, (width - contentConstraints.maxWidth) / 2);
        final titleStart = gutter + 16;
        return AppBar(
          title: title,
          centerTitle: false,
          automaticallyImplyLeading: false,
          leading: inlineBack == null
              ? null
              : Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: inlineBack,
                ),
          leadingWidth: math.max(kToolbarHeight, titleStart),
          titleSpacing: inlineBack == null ? titleStart : 0,
          actions: useSide ? [side] : actions,
          actionsPadding: useSide || actions.isEmpty
              ? null
              : EdgeInsets.only(right: gutter),
          bottom: bottom == null
              ? null
              : PreferredSize(
                  preferredSize: bottom!.preferredSize,
                  child: ContentColumn(
                    constraints: contentConstraints,
                    child: bottom!,
                  ),
                ),
          toolbarHeight: toolbarHeight,
          forceMaterialTransparency: true,
          scrolledUnderElevation: 0,
        );
      },
    );
  }
}

/// Рисуем кнопки за пределами SafeArea, сохраняя навигатор и тему страницы.
class _SideActions extends StatefulWidget {
  static const _gap = 8.0;
  static const _extent = kMinInteractiveDimension;

  final Rect area;
  final List<Widget> controls;
  final double? barHeight;

  const _SideActions({
    required this.area,
    required this.controls,
    required this.barHeight,
  });

  // Нижняя кнопка располагается на одной оси с рядом вкладок.
  double get bottomInset => switch (barHeight) {
    final height? => math.max(0, (height - _extent) / 2),
    null => 16,
  };

  bool get fits =>
      controls.isNotEmpty &&
      area.width >= _extent + 2 * _gap &&
      area.height >= controls.length * (_extent + _gap) + bottomInset;

  @override
  State<_SideActions> createState() => _SideActionsState();
}

class _SideActionsState extends State<_SideActions> {
  final _portal = OverlayPortalController()..show();

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayLocation: OverlayChildLocation.rootOverlay,
    overlayChildBuilder: (context) => Positioned(
      left: widget.area.center.dx - _SideActions._extent / 2,
      bottom:
          MediaQuery.sizeOf(context).height -
          widget.area.bottom +
          widget.bottomInset,
      child: Offstage(
        offstage:
            !Visibility.of(context) || ModalRoute.isCurrentOf(context) == false,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          shape: StadiumBorder(
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: _SideActions._gap,
            children: [
              for (final control in widget.controls)
                SizedBox.square(
                  dimension: _SideActions._extent,
                  child: control,
                ),
            ],
          ),
        ),
      ),
    ),
    child: const SizedBox.shrink(),
  );
}
