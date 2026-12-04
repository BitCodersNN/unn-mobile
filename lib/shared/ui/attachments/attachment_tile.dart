// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:unn_mobile/ui/unn_mobile_colors.dart';
import 'package:unn_mobile/ui/widgets/shimmer.dart';
import 'package:unn_mobile/ui/widgets/shimmer_loading.dart';

class AttachmentTile extends StatelessWidget {
  static const Map<String, Color> _extensionColors = {
    'pdf': Color(0xFFE5484D),
    'doc': Color(0xFF2F6DD6),
    'docx': Color(0xFF2F6DD6),
    'xls': Color(0xFF1C9459),
    'xlsx': Color(0xFF1C9459),
    'csv': Color(0xFF1C9459),
    'zip': Color(0xFF8E5FC1),
    'rar': Color(0xFF8E5FC1),
    '7z': Color(0xFF8E5FC1),
  };

  final String name;
  final String extension;
  final String sizeText;
  final IconData icon;
  final bool isLoading;
  final bool isDownloading;
  final bool useCardStyle;

  const AttachmentTile({
    required this.name,
    required this.extension,
    required this.sizeText,
    this.icon = Icons.description,
    this.isLoading = false,
    this.isDownloading = false,
    this.useCardStyle = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final content = Row(
      children: [
        ShimmerLoading(isLoading: isLoading, child: _buildLeadingIcon(theme)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ShimmerLoading(
                      isLoading: isLoading,
                      child: _buildTitle(theme, scaler),
                    ),
                  ),
                  if (!isLoading && isDownloading)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
              _buildSubtitle(theme),
            ],
          ),
        ),
        if (useCardStyle) ...[
          const SizedBox(width: 8),
          Icon(
            Icons.download_rounded,
            size: 20,
            color: theme.colorScheme.primary,
          ),
        ],
      ],
    );
    return _wrapContainer(theme, isLoading ? Shimmer(child: content) : content);
  }

  Widget _buildLeadingIcon(ThemeData theme) {
    if (!useCardStyle) {
      return Icon(icon, size: 30, color: theme.primaryColorLight);
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: _fileColor(theme),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: Colors.white),
    );
  }

  Widget _buildTitle(ThemeData theme, TextScaler scaler) {
    if (isLoading) {
      return Container(
        width: double.infinity,
        height: scaler.scale(20),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
        ),
      );
    }
    return Text(
      useCardStyle ? name : path.withoutExtension(name),
      overflow: TextOverflow.ellipsis,
      textScaler: scaler,
      style: useCardStyle
          ? theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)
          : const TextStyle(fontSize: 16),
    );
  }

  Widget _buildSubtitle(ThemeData theme) {
    if (useCardStyle) {
      return Text(
        '${extension.toUpperCase()} · $sizeText',
        style: TextStyle(
          color: theme.colorScheme.onSurfaceVariant,
          fontSize: 11,
        ),
      );
    }
    final extraColors = theme.extension<UnnMobileColors>();
    return Text(
      '$extension | $sizeText',
      style: TextStyle(color: extraColors?.ligtherTextColor),
    );
  }

  Widget _wrapContainer(ThemeData theme, Widget child) {
    if (!useCardStyle) {
      return ColoredBox(color: Colors.transparent, child: child);
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: child,
    );
  }

  Color _fileColor(ThemeData theme) =>
      _extensionColors[extension.toLowerCase()] ?? theme.colorScheme.primary;
}
