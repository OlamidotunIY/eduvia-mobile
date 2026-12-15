import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Searchable inbox conversation list pane for the Messages feature.
class MessagesConversationListPane extends StatelessWidget {
  const MessagesConversationListPane({
    super.key,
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
