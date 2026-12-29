import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/utils/rich_text_html.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:flutter/material.dart';

const _quickEmojis = ['👍', '❤️', '😂', '🎉', '🔥', '👏'];

/// Shared conversational message bubble used across messaging and AI chat workspaces.
class EduviaChatBubble extends StatelessWidget {
  const EduviaChatBubble({
    super.key,
    required this.content,
    required this.isMine,
    this.senderName,
    this.timestampText,
    this.maxWidth = 580,
    this.selectable = false,
    this.reactions = const [],
    this.currentUserId,
    this.onToggleReaction,
  });

  final String content;
  final bool isMine;
  final String? senderName;
  final String? timestampText;
  final double maxWidth;
  final bool selectable;
  final List<MessageReaction> reactions;
  final String? currentUserId;
  final ValueChanged<String>? onToggleReaction;

  void _showReactionPicker(BuildContext context) {
    if (onToggleReaction == null) return;
    final pallet = context.pallet;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: pallet.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _quickEmojis.map((emoji) {
              return InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () {
                  Navigator.of(ctx).pop();
                  onToggleReaction!(emoji);
                },
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(emoji, style: const TextStyle(fontSize: 26)),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textStyle = TextStyle(
      fontSize: 13.5,
      height: 1.45,
      color: isMine ? Colors.white : pallet.foreground,
    );
    final codeBgColor = isMine
        ? Colors.white.withValues(alpha: 0.16)
        : pallet.muted;
    final richSpan = buildRichHtmlTextSpan(
      html: content,
      baseStyle: textStyle,
      codeBgColor: codeBgColor,
    );

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onLongPress:
                onToggleReaction != null ? () => _showReactionPicker(context) : null,
            child: Container(
              margin: EdgeInsets.only(bottom: reactions.isEmpty ? 10 : 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(maxWidth: maxWidth),
              decoration: BoxDecoration(
                color: isMine ? pallet.primary : pallet.card,
                borderRadius: BorderRadius.circular(14),
                border: isMine ? null : Border.all(color: pallet.surfaceSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (senderName != null &&
                      senderName!.isNotEmpty &&
                      !isMine) ...[
                    Text(
                      senderName!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: pallet.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  if (selectable)
                    SelectableText.rich(richSpan)
                  else
                    Text.rich(richSpan),
                  if (timestampText != null && timestampText!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      timestampText!,
                      style: TextStyle(
                        fontSize: 10,
                        color: isMine
                            ? Colors.white.withValues(alpha: 0.78)
                            : pallet.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (reactions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: reactions.map((r) {
                  final reacted =
                      currentUserId != null && r.userIds.contains(currentUserId);
                  return InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onToggleReaction != null
                        ? () => onToggleReaction!(r.emoji)
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: reacted
                            ? pallet.primary.withValues(alpha: 0.14)
                            : pallet.card,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: reacted
                              ? pallet.primary.withValues(alpha: 0.45)
                              : pallet.border,
                        ),
                      ),
                      child: Text(
                        '${r.emoji} ${r.count}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: reacted ? pallet.primary : pallet.foreground,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
