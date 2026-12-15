import 'package:eduvia_mobile/core/common/widgets/eduvia_chat_bubble.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Active chat room section with header, message thread, and send composer.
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
    return Column(
      children: [
        // Room header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: pallet.card,
            border: Border(bottom: BorderSide(color: pallet.surfaceSubtle)),
          ),
          child: Row(
            children: [
              if (widget.showBackButton)
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: widget.onBack,
                ),
              Expanded(
                child: Text(
                  widget.conversation?.title ?? 'Conversation',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),

        // Messages list
        Expanded(
          child: widget.isLoading && widget.messages.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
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

        // Message composer
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          decoration: BoxDecoration(
            color: pallet.card,
            border: Border(top: BorderSide(color: pallet.surfaceSubtle)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'Write a message...',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide(color: pallet.surfaceSubtle),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: widget.isSending ? null : _submit,
                icon: const Icon(Icons.arrow_upward_rounded, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
