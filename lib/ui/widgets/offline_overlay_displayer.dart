// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';
import 'package:injector/injector.dart';
import 'package:unn_mobile/core/services/interfaces/authorisation/authorisation_refresh_service.dart';
import 'package:unn_mobile/shared/ui/feedback/offline_banner.dart';
import 'package:unn_mobile/ui/builders/online_status_builder.dart';

class OfflineOverlayDisplayer extends StatelessWidget {
  final Widget child;
  final double bottomOffset;

  const OfflineOverlayDisplayer({
    required this.child,
    super.key,
    this.bottomOffset = 0,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(child: child),
      OnlineStatusBuilder(
        builder: (context, online) => AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: online
              ? const SizedBox(width: double.infinity)
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + bottomOffset),
                    child: OfflineBanner(
                      onRetry: () => Injector.appInstance
                          .get<AuthRefreshService>()
                          .refreshLogin(),
                    ),
                  ),
                ),
        ),
      ),
    ],
  );
}
