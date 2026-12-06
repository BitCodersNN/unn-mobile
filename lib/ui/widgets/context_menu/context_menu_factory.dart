// SPDX-License-Identifier: Apache-2.0
// Copyright 2025 BitCodersNN

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unn_mobile/core/misc/haptic_utils.dart';
import 'package:unn_mobile/core/misc/html_utils/html_to_plain_text.dart';
import 'package:unn_mobile/core/misc/pluralization.dart';
import 'package:unn_mobile/core/models/feed/rating_list.dart';
import 'package:unn_mobile/core/viewmodels/main_page/common/reaction_view_model_base.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/feed_comment_view_model.dart';
import 'package:unn_mobile/core/viewmodels/main_page/feed/feed_post_view_model.dart';
import 'package:unn_mobile/ui/actions/reaction_actions.dart';
import 'package:unn_mobile/ui/widgets/context_menu/context_menu_action.dart';
import 'package:unn_mobile/ui/widgets/platform_share_icon.dart';

List<ContextMenuAction> createMessageActions({
  required BuildContext context,
  required ReactionViewModelBase model,
  required String? text,
  required VoidCallback onReply,
}) => [
  _reactionAction(context, model),
  if (text != null) _copyTextAction(text),
  ContextMenuAction.text(
    label: 'Ответить',
    onTap: onReply,
    leadingIcon: const Icon(Icons.reply, size: 18),
  ),
];

List<ContextMenuAction> createPostActions({
  required BuildContext context,
  required FeedPostViewModel model,
  required ValueChanged<FeedPostViewModel> onShare,
  required VoidCallback onTogglePin,
  VoidCallback? onViewReactions,
  bool includeReactions = true,
}) => [
  ?_buildViewReactionsAction(model.reactionViewModel, onViewReactions),
  if (includeReactions && model.reactionViewModel != null)
    _reactionAction(context, model.reactionViewModel!),
  _copyTextAction(htmlToPlainText(model.postText)),
  ContextMenuAction.text(
    label: model.isPinned ? 'Открепить' : 'Закрепить',
    onTap: onTogglePin,
    enabled: !model.isPinUpdating,
    leadingIcon: Icon(
      model.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
      size: 18,
    ),
  ),
  ContextMenuAction.text(
    label: 'Поделиться',
    onTap: () => onShare(model),
    leadingIcon: const PlatformShareIcon(size: 18),
  ),
];

List<ContextMenuAction> createCommentActions({
  required BuildContext context,
  required FeedCommentViewModel model,
  VoidCallback? onViewReactions,
  bool includeReactions = true,
}) => [
  ?_buildViewReactionsAction(model.reactionViewModel, onViewReactions),
  if (includeReactions && model.reactionViewModel != null)
    _reactionAction(context, model.reactionViewModel!),
  _copyTextAction(htmlToPlainText(model.message)),
];

ContextMenuAction? _buildViewReactionsAction(
  ReactionViewModelBase? reactions,
  VoidCallback? onTap,
) {
  if (onTap == null || reactions == null || !reactions.canViewReactions) {
    return null;
  }
  return ContextMenuAction.text(
    label: formatReactionsCount(reactions.reactionCount),
    onTap: onTap,
    leadingIcon: const Icon(Icons.favorite_border_rounded, size: 18),
    trailing: _ReactionsSummaryTrailing(
      reactions: reactions.activeReactions.take(3).toList(),
    ),
  );
}

ContextMenuAction _copyTextAction(String text) => ContextMenuAction.text(
  label: 'Скопировать текст',
  onTap: () => Clipboard.setData(ClipboardData(text: text)),
  leadingIcon: const Icon(Icons.content_copy, size: 18),
);

ContextMenuAction _reactionAction(
  BuildContext context,
  ReactionViewModelBase model,
) => ContextMenuAction.custom(
  child: SizedBox(
    width: 280,
    child: Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final reaction in ReactionType.values)
              GestureDetector(
                onTap: () {
                  triggerHaptic(HapticIntensity.selection);
                  if (model.currentReaction != reaction) {
                    ReactionActions.of(context, model).toggleReaction(reaction);
                  }
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundImage: AssetImage(reaction.assetName),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  ),
);

class _ReactionsSummaryTrailing extends StatelessWidget {
  static const double _iconSize = 22;
  static const double _overlapStep = 14;

  final List<ReactionType> reactions;

  const _ReactionsSummaryTrailing({required this.reactions});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final stackWidth = reactions.isEmpty
        ? 0.0
        : _iconSize + (reactions.length - 1) * _overlapStep;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (reactions.isNotEmpty) ...[
          SizedBox(
            width: stackWidth,
            height: _iconSize,
            child: Stack(
              children: [
                for (var i = reactions.length - 1; i >= 0; i--)
                  Positioned(
                    left: i * _overlapStep,
                    child: Container(
                      width: _iconSize,
                      height: _iconSize,
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.surfaceContainerLowest,
                          width: 1.5,
                        ),
                      ),
                      child: Image.asset(reactions[i].assetName),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 4),
        ],
        Icon(
          Icons.chevron_right_rounded,
          size: 20,
          color: colors.onSurfaceVariant,
        ),
      ],
    );
  }
}
