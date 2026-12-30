import 'package:eduvia_mobile/core/common/widgets/eduvia_chat_bubble.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/conversation_offers_strip.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Active chat room section with unified [EduviaHeader], auto-scrolling message
/// thread, reactions, and rich-text formatting composer matching Eduvia Web.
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
    this.onToggleReaction,
    this.onBack,
  });

  final ChatConversation? conversation;
  final List<ChatMessage> messages;
  final String currentUserId;
  final bool isLoading;
  final bool isSending;
  final bool showBackButton;
  final ValueChanged<String> onSend;
  final void Function(String messageId, String emoji)? onToggleReaction;
  final VoidCallback? onBack;

  @override
  State<MessagesChatRoomPane> createState() => _MessagesChatRoomPaneState();
}

class _MessagesChatRoomPaneState extends State<MessagesChatRoomPane> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _hasText = false;
  bool _showFormattingBar = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
    _scrollToBottom();
  }

  @override
  void didUpdateWidget(covariant MessagesChatRoomPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length != oldWidget.messages.length ||
        widget.conversation?.id != oldWidget.conversation?.id) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  static String _toTipTapHtml(String raw) {
    String escapeHtml(String input) => input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');

    String applyInline(String line) {
      var out = escapeHtml(line);
      out = out.replaceAllMapped(
        RegExp(r'\*\*(.+?)\*\*'),
        (m) => '<strong>${m.group(1)}</strong>',
      );
      out = out.replaceAllMapped(
        RegExp(r'_(.+?)_'),
        (m) => '<em>${m.group(1)}</em>',
      );
      out = out.replaceAllMapped(
        RegExp(r'`(.+?)`'),
        (m) => '<code>${m.group(1)}</code>',
      );
      return out;
    }

    final lines = raw.split('\n');
    final buffer = StringBuffer();
    var inList = false;
    for (final rawLine in lines) {
      final trimmed = rawLine.trimRight();
      if (trimmed.startsWith('- ')) {
        if (!inList) {
          buffer.write('<ul>');
          inList = true;
        }
        buffer.write('<li><p>${applyInline(trimmed.substring(2))}</p></li>');
      } else {
        if (inList) {
          buffer.write('</ul>');
          inList = false;
        }
        if (trimmed.trim().isNotEmpty) {
          buffer.write('<p>${applyInline(trimmed)}</p>');
        }
      }
    }
    if (inList) buffer.write('</ul>');
    return buffer.toString();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isSending) return;
    _controller.clear();
    widget.onSend(_toTipTapHtml(text));
    _scrollToBottom();
  }

  void _wrapSelection(String prefix, [String? suffix]) {
    final endToken = suffix ?? prefix;
    final value = _controller.value;
    final sel = value.selection;
    final text = value.text;

    if (!sel.isValid || sel.isCollapsed) {
      final insertPos = sel.isValid ? sel.start : text.length;
      final next =
          '${text.substring(0, insertPos)}$prefix$endToken${text.substring(insertPos)}';
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: insertPos + prefix.length),
      );
      return;
    }

    final selected = text.substring(sel.start, sel.end);
    final next =
        '${text.substring(0, sel.start)}$prefix$selected$endToken${text.substring(sel.end)}';
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection(
        baseOffset: sel.start + prefix.length,
        extentOffset: sel.end + prefix.length,
      ),
    );
  }

  void _insertBulletLine() {
    final value = _controller.value;
    final text = value.text;
    final pos = value.selection.isValid ? value.selection.start : text.length;
    final needsNewline = pos > 0 && text[pos - 1] != '\n';
    final prefix = needsNewline ? '\n- ' : '- ';
    final next = '${text.substring(0, pos)}$prefix${text.substring(pos)}';
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: pos + prefix.length),
    );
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
                      controller: _scrollController,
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
                          reactions: msg.reactions,
                          currentUserId: widget.currentUserId,
                          onToggleReaction: widget.onToggleReaction != null
                              ? (emoji) =>
                                  widget.onToggleReaction!(msg.id, emoji)
                              : null,
                        );
                      },
                    ),
        ),

        if (conv != null)
          ConversationOffersStrip(
            conversationId: conv.id,
            currentUserId: widget.currentUserId,
          ),

        // Rich-text carded message composer
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
              decoration: BoxDecoration(
                color: pallet.card,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: pallet.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_showFormattingBar) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FormatBtn(
                            icon: LucideIcons.bold,
                            tooltip: 'Bold',
                            onTap: () => _wrapSelection('**'),
                          ),
                          _FormatBtn(
                            icon: LucideIcons.italic,
                            tooltip: 'Italic',
                            onTap: () => _wrapSelection('*'),
                          ),
                          _FormatBtn(
                            icon: LucideIcons.underline,
                            tooltip: 'Underline',
                            onTap: () => _wrapSelection('__'),
                          ),
                          _FormatBtn(
                            icon: LucideIcons.strikethrough,
                            tooltip: 'Strikethrough',
                            onTap: () => _wrapSelection('~~'),
                          ),
                          _FormatBtn(
                            icon: LucideIcons.code,
                            tooltip: 'Inline code',
                            onTap: () => _wrapSelection('`'),
                          ),
                          _FormatBtn(
                            icon: LucideIcons.list,
                            tooltip: 'Bullet list',
                            onTap: _insertBulletLine,
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 8, color: pallet.border),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Formatting',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(
                          () => _showFormattingBar = !_showFormattingBar,
                        ),
                        icon: Icon(
                          LucideIcons.type,
                          size: 18,
                          color: _showFormattingBar
                              ? pallet.primary
                              : pallet.mutedForeground,
                        ),
                      ),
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
                      const SizedBox(width: 6),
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
                              : const Icon(LucideIcons.arrowUp, size: 18),
                        ),
                      ),
                    ],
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

class _FormatBtn extends StatelessWidget {
  const _FormatBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: const EdgeInsets.all(6),
      onPressed: onTap,
      icon: Icon(icon, size: 15, color: pallet.mutedForeground),
    );
  }
}
