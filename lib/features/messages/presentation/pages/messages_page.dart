import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/responsive/responsive_scaffold_body.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/messages/data/datasources/messages_remote_data_source.dart';
import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/messages_chat_room_pane.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/messages_conversation_list_pane.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/messages_empty_selection_pane.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/new_chat_sheet.dart';
import 'package:eduvia_mobile/router/paths/messages_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Responsive Messages page:
/// - Renders [MessagesConversationListPane] + [MessagesChatRoomPane] (or [MessagesEmptySelectionPane])
///   side-by-side via [ResponsiveMasterDetail] on tablets, or pushes into the room on phones.
class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  MessagesBloc? _bloc;
  String? _loadedKey;

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  MessagesBloc _ensureBloc(User? user) {
    final bloc = _bloc ??= sl<MessagesBloc>();
    final key = '${user?.id ?? ''}:${user?.activeOrganizationId ?? ''}';
    if (user != null && _loadedKey != key) {
      _loadedKey = key;
      bloc.add(MessagesLoadRequested(orgId: user.activeOrganizationId));
    }
    return bloc;
  }

  void _sendMessage(MessagesBloc bloc, MessagesState state, User? user, String text) {
    if (user == null || state.selectedConversationId == null) return;
    bloc.add(
      MessagesSendRequested(
        conversationId: state.selectedConversationId!,
        senderId: user.id,
        content: text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final s = cubit.state;
      return s is AppUserAuthenticated ? s.user : null;
    });
    final bloc = _ensureBloc(user);
    final isExpanded = context.isExpanded;

    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: BlocBuilder<MessagesBloc, MessagesState>(
          builder: (context, state) {
            // 1. Inbox Conversation List Section
            final inboxPane = MessagesConversationListPane(
              state: state,
              onSearch: (q) => bloc.add(MessagesSearchChanged(q)),
              onRefresh: () => bloc.add(
                MessagesLoadRequested(orgId: user?.activeOrganizationId),
              ),
              onNewChat: user?.activeOrganizationId == null ||
                      user!.activeOrganizationId!.isEmpty
                  ? null
                  : () async {
                      final contact = await showNewChatSheet(
                        context,
                        orgId: user.activeOrganizationId,
                      );
                      if (contact == null || !mounted) return;
                      try {
                        final id = await sl<MessagesRemoteDataSource>()
                            .createConversation(
                          orgId: user.activeOrganizationId!,
                          currentUserId: user.id,
                          currentUserRole: user.userType,
                          contact: contact,
                        );
                        if (!mounted || id == null) return;
                        bloc.add(
                          MessagesLoadRequested(
                            orgId: user.activeOrganizationId,
                          ),
                        );
                        if (!isExpanded) {
                          if (!context.mounted) return;
                          context.push(MessagesPaths.room(id));
                        } else {
                          bloc.add(MessagesConversationSelected(id));
                        }
                      } on Object catch (err) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Could not start chat: $err')),
                        );
                      }
                    },
              onSelect: (conv) {
                if (!isExpanded) {
                  context.push(MessagesPaths.room(conv.id), extra: conv);
                } else {
                  bloc.add(MessagesConversationSelected(conv.id));
                }
              },
            );

            if (!isExpanded) return inboxPane;

            // 2. Tablet Master-Detail (Inbox + Chat Room)
            return ResponsiveMasterDetail(
              masterFlex: 4,
              detailFlex: 6,
              gap: 0,
              master: Container(
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: context.pallet.surfaceSubtle),
                  ),
                ),
                child: inboxPane,
              ),
              detail: state.selectedConversationId == null
                  ? const MessagesEmptySelectionPane()
                  : MessagesChatRoomPane(
                      conversation: state.selectedConversation,
                      messages: state.activeMessages,
                      currentUserId: user?.id ?? '',
                      isLoading: state.isLoadingRoom,
                      isSending: state.isSending,
                      showBackButton: false,
                      onSend: (text) => _sendMessage(bloc, state, user, text),
                      onToggleReaction: (messageId, emoji) {
                        if (user == null || state.selectedConversationId == null) {
                          return;
                        }
                        bloc.add(
                          MessagesReactionToggled(
                            conversationId: state.selectedConversationId!,
                            messageId: messageId,
                            userId: user.id,
                            emoji: emoji,
                          ),
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }
}
