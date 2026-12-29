// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/widgets.dart';

/// Единая ширина для заголовка и содержимого страницы.
class ContentColumn extends StatelessWidget {
  static const reading = BoxConstraints(maxWidth: 720);
  static const settings = BoxConstraints(maxWidth: 640);

  final BoxConstraints constraints;
  final Widget child;

  const ContentColumn({
    required this.constraints,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(constraints: constraints, child: child),
  );
}
