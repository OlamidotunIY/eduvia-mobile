import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/messages_chat_room_pane.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Full-height standalone Chatroom page pushed outside the bottom navigation
/// shell so the conversation fills the entire screen without bottom tabs.
class MessagesRoomPage extends StatefulWidget {
  const MessagesRoomPage({
    super.key,
    required this.conversationId,
    this.initialConversation,
  });

  final String conversationId;
  final ChatConversation? initialConversation;

  @override
  State<MessagesRoomPage> createState() => _MessagesRoomPageState();
}

class _MessagesRoomPageState extends State<MessagesRoomPage> {
  MessagesBloc? _bloc;
  String? _loadedKey;

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  MessagesBloc _ensureBloc(User? user) {
    final bloc = _bloc ??= sl<MessagesBloc>();
    final key =
        '${user?.id ?? ''}:${user?.activeOrganizationId ?? ''}:${widget.conversationId}';
    if (user != null && _loadedKey != key) {
      _loadedKey = key;
      bloc
        ..add(MessagesLoadRequested(orgId: user.activeOrganizationId))
        ..add(MessagesConversationSelected(widget.conversationId));
    }
    return bloc;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final s = cubit.state;
      return s is AppUserAuthenticated ? s.user : null;
    });
    final bloc = _ensureBloc(user);

    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: BlocBuilder<MessagesBloc, MessagesState>(
          builder: (context, state) {
            final conv =
                state.selectedConversation ?? widget.initialConversation;
            return MessagesChatRoomPane(
              conversation: conv,
              messages: state.activeMessages,
              currentUserId: user?.id ?? '',
              isLoading: state.isLoadingRoom,
              isSending: state.isSending,
              showBackButton: true,
              onBack: () => context.pop(),
              onSend: (text) {
                if (user == null) return;
                bloc.add(
                  MessagesSendRequested(
                    conversationId: widget.conversationId,
                    senderId: user.id,
                    content: text,
                  ),
                );
              },
              onToggleReaction: (messageId, emoji) {
                if (user == null) return;
                bloc.add(
                  MessagesReactionToggled(
                    conversationId: widget.conversationId,
                    messageId: messageId,
                    userId: user.id,
                    emoji: emoji,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
