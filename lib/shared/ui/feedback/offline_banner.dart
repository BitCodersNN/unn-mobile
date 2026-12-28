// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';

class OfflineBanner extends StatefulWidget {
  final Future<void> Function() onRetry;

  const OfflineBanner({required this.onRetry, super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  Future<void>? _retry;

  void _retryConnection() {
    final request = widget.onRetry();
    setState(() {
      _retry = request;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      heightFactor: 1,
      child: Material(
        color: colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      'Нет соединения',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FutureBuilder<void>(future: _retry, builder: _buildRetryButton),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRetryButton(BuildContext context, AsyncSnapshot<void> snapshot) {
    final primary = Theme.of(context).colorScheme.primary;
    final waiting = snapshot.connectionState == ConnectionState.waiting;
    return IconButton.filledTonal(
      tooltip: waiting ? 'Проверка соединения' : 'Повторить подключение',
      style: IconButton.styleFrom(
        foregroundColor: primary,
        backgroundColor: primary.withValues(alpha: 0.12),
        minimumSize: const Size.square(36),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      onPressed: waiting ? null : _retryConnection,
      icon: waiting
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2),
            )
          : const Icon(Icons.refresh_rounded, size: 20),
    );
  }
}
