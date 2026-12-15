import 'package:eduvia_mobile/core/common/widgets/eduvia_chat_bubble.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Active chat room section with unified [EduviaHeader], message thread, and
/// carded composer matching Command Center.
class MessagesChatRoomPane extends StatefulWidget {
  const MessagesChatRoomPane({
    super.key,
    required this.conversation,
    required this.messages,
    required this.currentUserId,
    required this.isLoading,
    required this.isSending,
    required this.showBackButton,
    required this.onSend,
    this.onBack,
  });

  final ChatConversation? conversation;
  final List<ChatMessage> messages;
  final String currentUserId;
  final bool isLoading;
  final bool isSending;
  final bool showBackButton;
  final ValueChanged<String> onSend;
  final VoidCallback? onBack;

  @override
  State<MessagesChatRoomPane> createState() => _MessagesChatRoomPaneState();
}

class _MessagesChatRoomPaneState extends State<MessagesChatRoomPane> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isSending) return;
    _controller.clear();
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final conv = widget.conversation;
    final isGroup =
        conv != null &&
        (conv.type == 'group' || conv.type == 'classroom_group');

    return Column(
      children: [
        EduviaHeader(
          title: conv?.title ?? 'Conversation',
          subtitle: isGroup ? 'Classroom group' : 'Direct message',
          showBackButton: widget.showBackButton,
          onBackPressed: widget.onBack,
          showBottomBorder: true,
        ),

        // Messages list
        Expanded(
          child: widget.isLoading && widget.messages.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : widget.messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No messages yet. Start the conversation below.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: pallet.mutedForeground),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      itemCount: widget.messages.length,
                      itemBuilder: (context, index) {
                        final msg = widget.messages[index];
                        return EduviaChatBubble(
                          content: msg.content,
                          isMine: msg.senderId == widget.currentUserId,
                          senderName: msg.senderName,
                          timestampText:
                              DateFormat.jm().format(msg.createdAt.toLocal()),
                          maxWidth: 320,
                        );
                      },
                    ),
        ),

        // Carded message composer
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
              decoration: BoxDecoration(
                color: pallet.card,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: pallet.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        hintText: 'Write a message…',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: IconButton.filled(
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(
                        backgroundColor: _hasText && !widget.isSending
                            ? pallet.primary
                            : pallet.muted,
                        foregroundColor: _hasText && !widget.isSending
                            ? pallet.primaryForeground
                            : pallet.mutedForeground,
                      ),
                      onPressed:
                          (_hasText && !widget.isSending) ? _submit : null,
                      icon: widget.isSending
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: pallet.primaryForeground,
                              ),
                            )
                          : const Icon(Icons.arrow_upward_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
