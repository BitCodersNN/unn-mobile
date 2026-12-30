// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:material_ui/material_ui.dart';
import 'package:unn_mobile/ui/views/main_page/settings/widgets/palette_preview/mini_preview_primitives.dart';

class SlotHighlight extends StatelessWidget {
  final bool active;
  final Widget child;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const SlotHighlight({
    required this.active,
    required this.borderRadius,
    required this.onTap,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: MiniPreviewStyle.animationDuration,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.2),
                    blurRadius: 10,
                    spreadRadius: 0.5,
                  ),
                ]
              : null,
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: active ? primary.withValues(alpha: 0.08) : null,
            border: active
                ? Border.all(color: primary.withValues(alpha: 0.85), width: 1.5)
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
