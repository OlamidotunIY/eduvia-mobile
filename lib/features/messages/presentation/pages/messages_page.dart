import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/responsive/responsive_scaffold_body.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Responsive Messages page mirroring `eduvia-web`'s MessagesPage:
/// - Tablets (`>= 840dp`): 2-pane `ResponsiveMasterDetail` (Inbox + Active Chat Room).
/// - Phones (`< 840dp`): Full-screen Inbox; tapping a thread opens the Chat Room view.
class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  MessagesBloc? _bloc;
  String? _loadedKey;
  bool _mobileInRoom = false;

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
        body: SafeArea(
          child: BlocBuilder<MessagesBloc, MessagesState>(
            builder: (context, state) {
              if (!isExpanded &&
                  _mobileInRoom &&
                  state.selectedConversationId != null) {
                return _ChatRoomPane(
                  conversation: state.selectedConversation,
                  messages: state.activeMessages,
                  currentUserId: user?.id ?? '',
                  isLoading: state.isLoadingRoom,
                  isSending: state.isSending,
                  showBackButton: true,
                  onBack: () => setState(() => _mobileInRoom = false),
                  onSend: (text) {
                    if (user == null || state.selectedConversationId == null) {
                      return;
                    }
                    bloc.add(
                      MessagesSendRequested(
                        conversationId: state.selectedConversationId!,
                        senderId: user.id,
                        content: text,
                      ),
                    );
                  },
                );
              }

              final inboxPane = _ConversationListPane(
                state: state,
                onSearch: (q) => bloc.add(MessagesSearchChanged(q)),
                onRefresh: () => bloc.add(
                  MessagesLoadRequested(orgId: user?.activeOrganizationId),
                ),
                onSelect: (conv) {
                  bloc.add(MessagesConversationSelected(conv.id));
                  if (!isExpanded) {
                    setState(() => _mobileInRoom = true);
                  }
                },
              );

              if (isExpanded) {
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
                      ? const _EmptyChatSelectionPane()
                      : _ChatRoomPane(
                          conversation: state.selectedConversation,
                          messages: state.activeMessages,
                          currentUserId: user?.id ?? '',
                          isLoading: state.isLoadingRoom,
                          isSending: state.isSending,
                          showBackButton: false,
                          onSend: (text) {
                            if (user == null ||
                                state.selectedConversationId == null) {
                              return;
                            }
                            bloc.add(
                              MessagesSendRequested(
                                conversationId: state.selectedConversationId!,
                                senderId: user.id,
                                content: text,
                              ),
                            );
                          },
                        ),
                );
              }

              return inboxPane;
            },
          ),
        ),
      ),
    );
  }
}

class _ConversationListPane extends StatelessWidget {
  const _ConversationListPane({
    required this.state,
    required this.onSearch,
    required this.onRefresh,
    required this.onSelect,
  });

  final MessagesState state;
  final ValueChanged<String> onSearch;
  final VoidCallback onRefresh;
  final ValueChanged<ChatConversation> onSelect;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final list = state.filteredConversations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Text(
            'Messages',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: pallet.foreground,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: 'Search conversations...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              isDense: true,
              filled: true,
              fillColor: pallet.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: pallet.surfaceSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: pallet.surfaceSubtle),
              ),
            ),
          ),
        ),
        Expanded(
          child: state.isLoadingList && list.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 40,
                              color: pallet.mutedForeground.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No conversations yet',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Direct chats with teachers, parents, and classrooms will appear here.',
                              style: textTheme.bodySmall?.copyWith(
                                color: pallet.mutedForeground,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => onRefresh(),
                      child: ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          indent: 68,
                          color: pallet.surfaceSubtle,
                        ),
                        itemBuilder: (context, index) {
                          final conv = list[index];
                          final isSelected =
                              conv.id == state.selectedConversationId;
                          return ListTile(
                            selected: isSelected,
                            selectedTileColor: pallet.primary.withValues(
                              alpha: 0.08,
                            ),
                            onTap: () => onSelect(conv),
                            leading: CircleAvatar(
                              backgroundColor: pallet.primary.withValues(
                                alpha: 0.14,
                              ),
                              child: Text(
                                conv.title.isNotEmpty
                                    ? conv.title[0].toUpperCase()
                                    : 'C',
                                style: TextStyle(
                                  color: pallet.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(
                              conv.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: conv.lastMessagePreview != null
                                ? Text(
                                    conv.lastMessagePreview!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: pallet.mutedForeground,
                                    ),
                                  )
                                : null,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (conv.lastMessageAt != null)
                                  Text(
                                    DateFormat.jm().format(
                                      conv.lastMessageAt!.toLocal(),
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: pallet.mutedForeground,
                                    ),
                                  ),
                                if (conv.unreadCount > 0) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: pallet.primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${conv.unreadCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}

class _ChatRoomPane extends StatefulWidget {
  const _ChatRoomPane({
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
  State<_ChatRoomPane> createState() => _ChatRoomPaneState();
}

class _ChatRoomPaneState extends State<_ChatRoomPane> {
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
                    final isMine = msg.senderId == widget.currentUserId;
                    return Align(
                      alignment:
                          isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        constraints: const BoxConstraints(maxWidth: 320),
                        decoration: BoxDecoration(
                          color: isMine ? pallet.primary : pallet.card,
                          borderRadius: BorderRadius.circular(14),
                          border: isMine
                              ? null
                              : Border.all(color: pallet.surfaceSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!isMine && msg.senderName != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Text(
                                  msg.senderName!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: pallet.primary,
                                  ),
                                ),
                              ),
                            Text(
                              msg.content,
                              style: TextStyle(
                                fontSize: 13.5,
                                color:
                                    isMine ? Colors.white : pallet.foreground,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              DateFormat.jm().format(msg.createdAt.toLocal()),
                              style: TextStyle(
                                fontSize: 10,
                                color: isMine
                                    ? Colors.white70
                                    : pallet.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _EmptyChatSelectionPane extends StatelessWidget {
  const _EmptyChatSelectionPane();

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.forum_outlined,
            size: 44,
            color: pallet.mutedForeground.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 12),
          Text(
            'Select a conversation',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
