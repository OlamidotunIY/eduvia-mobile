import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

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
  });

  final String content;
  final bool isMine;
  final String? senderName;
  final String? timestampText;
  final double maxWidth;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
            if (senderName != null && senderName!.isNotEmpty && !isMine) ...[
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
              SelectableText(
                content,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: isMine ? Colors.white : pallet.foreground,
                ),
              )
            else
              Text(
                content,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: isMine ? Colors.white : pallet.foreground,
                ),
              ),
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
    );
  }
}
