// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';

class ContextMenuAction {
  final Widget child;
  final Widget? trailing;
  final bool enabled;
  final VoidCallback? onTap;

  const ContextMenuAction({
    required this.child,
    this.trailing,
    this.enabled = true,
    this.onTap,
  });

  factory ContextMenuAction.text({
    required String label,
    VoidCallback? onTap,
    Widget? leadingIcon,
    Widget? trailing,
    bool enabled = true,
  }) => ContextMenuAction(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[leadingIcon, const SizedBox(width: 12)],
        Flexible(child: Text(label)),
      ],
    ),
    trailing: trailing,
    onTap: onTap,
    enabled: enabled,
  );

  factory ContextMenuAction.custom({required Widget child}) =>
      ContextMenuAction(child: child, enabled: false);
}
