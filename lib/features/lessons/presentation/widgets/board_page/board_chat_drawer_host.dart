/// Purpose:
///   Lightweight side-drawer host wrapping [MessagesChatRoomPane] inside the lesson board.
///
/// Responsibilities:
///   - Auto-selects the classroom group conversation when available.
///   - Dispatches message sends and emoji reactions to the shared [MessagesBloc].
library;

import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/messages_chat_room_pane.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BoardChatDrawerHost extends StatefulWidget {
  const BoardChatDrawerHost({
    super.key,
    required this.chatBloc,
    required this.currentUserId,
    required this.onClose,
  });

  final MessagesBloc chatBloc;
  final String currentUserId;
  final VoidCallback onClose;

  @override
  State<BoardChatDrawerHost> createState() => _BoardChatDrawerHostState();
}

class _BoardChatDrawerHostState extends State<BoardChatDrawerHost> {
  bool _autoSelected = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.chatBloc,
      child: BlocBuilder<MessagesBloc, MessagesState>(
        builder: (context, state) {
          if (!_autoSelected &&
              state.selectedConversationId == null &&
              state.conversations.isNotEmpty) {
            _autoSelected = true;
            final preferred = state.conversations.firstWhere(
              (c) => c.type == 'classroom_group' || c.type == 'group',
              orElse: () => state.conversations.first,
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              widget.chatBloc.add(MessagesConversationSelected(preferred.id));
            });
          }

          return MessagesChatRoomPane(
            conversation: state.selectedConversation,
            messages: state.activeMessages,
            currentUserId: widget.currentUserId,
            isLoading: state.isLoadingList || state.isLoadingRoom,
            isSending: state.isSending,
            showBackButton: true,
            onBack: widget.onClose,
            onSend: (text) {
              final convId = state.selectedConversationId;
              if (convId == null || widget.currentUserId.isEmpty) return;
              widget.chatBloc.add(
                MessagesSendRequested(
                  conversationId: convId,
                  senderId: widget.currentUserId,
                  content: text,
                ),
              );
            },
            onToggleReaction: (msgId, emoji) {
              final convId = state.selectedConversationId;
              if (convId == null || widget.currentUserId.isEmpty) return;
              widget.chatBloc.add(
                MessagesReactionToggled(
                  conversationId: convId,
                  messageId: msgId,
                  userId: widget.currentUserId,
                  emoji: emoji,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
