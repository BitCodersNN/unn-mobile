// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:unn_mobile/shared/ui/layout/primary_pane.dart';

/// При нехватке высоты заголовок и кнопки прокручиваются вместе с содержимым.
bool shouldScrollSheetSections(
  BuildContext context,
  BoxConstraints constraints,
) {
  const minHeight = 320.0;
  const bodySize = 16.0;
  final scale = MediaQuery.textScalerOf(context).scale(bodySize) / bodySize;
  return constraints.maxHeight < minHeight * scale;
}

Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double? heightFactor = 0.94,
  Offset? anchorPoint,
  Color? backgroundColor,
}) {
  assert(heightFactor == null || (heightFactor > 0 && heightFactor <= 1));
  final navigator = Navigator.of(context, rootNavigator: true);
  final labels = MaterialLocalizations.of(context);
  return navigator.push(
    _AppSheetRoute<T>(
      anchorPoint: anchorPoint,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: labels.scrimLabel,
      barrierOnTapHint: labels.scrimOnTapHint(labels.bottomSheetLabel),
      modalBarrierColor: Theme.of(context).bottomSheetTheme.modalBarrierColor,
      backgroundColor: backgroundColor,
      builder: (context) => heightFactor == null
          ? SafeArea(
              top: false,
              child: SingleChildScrollView(child: builder(context)),
            )
          : FractionallySizedBox(
              heightFactor: heightFactor,
              child: builder(context),
            ),
    ),
  );
}

class _AppSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _AppSheetRoute({
    required super.builder,
    required super.anchorPoint,
    required super.capturedThemes,
    required super.barrierLabel,
    required super.barrierOnTapHint,
    required super.modalBarrierColor,
    required super.backgroundColor,
  }) : super(
         isScrollControlled: true,
         useSafeArea: true,
         showDragHandle: true,
         constraints: const BoxConstraints(maxWidth: 640),
         shape: const RoundedRectangleBorder(
           borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
         ),
         clipBehavior: Clip.antiAlias,
       );

  // Сначала выбираем область. Иначе SafeArea сдвинет координаты сгиба.
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => PrimaryPane(
    anchorPoint: anchorPoint,
    backgroundColor: Colors.transparent,
    child: Builder(
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: super.buildPage(context, animation, secondaryAnimation),
      ),
    ),
  );
}
