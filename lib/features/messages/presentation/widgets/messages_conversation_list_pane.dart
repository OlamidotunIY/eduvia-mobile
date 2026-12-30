import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:eduvia_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Searchable inbox conversation list pane using the unified [EduviaHeader].
class MessagesConversationListPane extends StatelessWidget {
  const MessagesConversationListPane({
    super.key,
    required this.state,
    required this.onSearch,
    required this.onRefresh,
    required this.onSelect,
    this.onNewChat,
  });

  final MessagesState state;
  final ValueChanged<String> onSearch;
  final VoidCallback onRefresh;
  final ValueChanged<ChatConversation> onSelect;
  final VoidCallback? onNewChat;

  static String _stripHtmlPreview(String raw) {
    return raw
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'</p>\s*<p[^>]*>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final list = state.filteredConversations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EduviaHeader(
          title: 'Messages',
          subtitle: 'Classrooms & direct chats',
          actions: [
            if (onNewChat != null)
              EduviaHeaderIconAction(
                icon: Icons.add_comment_outlined,
                tooltip: 'New message',
                transparentBackground: true,
                onPressed: onNewChat,
              ),
            EduviaHeaderIconAction(
              icon: Icons.refresh_rounded,
              tooltip: 'Refresh conversations',
              transparentBackground: true,
              onPressed: onRefresh,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: 'Search conversations...',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              isDense: true,
              filled: true,
              fillColor: pallet.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: BorderSide(color: pallet.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: BorderSide(color: pallet.border),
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
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final c = list[index];
                          final selected = c.id == state.selectedConversationId;
                          final isGroup =
                              c.type == 'group' || c.type == 'classroom_group';

                          return InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            onTap: () => onSelect(c),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? pallet.primary.withValues(alpha: 0.08)
                                    : pallet.card,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: Border.all(
                                  color: selected
                                      ? pallet.primary.withValues(alpha: 0.35)
                                      : pallet.border.withValues(alpha: 0.65),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: isGroup
                                          ? pallet.primary
                                              .withValues(alpha: 0.12)
                                          : pallet.muted,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      isGroup
                                          ? Icons.groups_rounded
                                          : Icons.person_outline_rounded,
                                      size: 20,
                                      color: isGroup
                                          ? pallet.primary
                                          : pallet.mutedForeground,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                c.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            if (c.lastMessageAt != null)
                                              Text(
                                                DateFormat.jm().format(
                                                  c.lastMessageAt!.toLocal(),
                                                ),
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: pallet.mutedForeground,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                (c.lastMessagePreview != null &&
                                                        _stripHtmlPreview(c.lastMessagePreview!).isNotEmpty)
                                                    ? _stripHtmlPreview(c.lastMessagePreview!)
                                                    : (isGroup
                                                        ? 'Classroom group chat'
                                                        : 'Direct conversation'),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: pallet.mutedForeground,
                                                ),
                                              ),
                                            ),
                                            if (c.unreadCount > 0) ...[
                                              const SizedBox(width: 8),
                                              EduviaBadge(
                                                label: '${c.unreadCount}',
                                                variant:
                                                    EduviaBadgeVariant.primary,
                                                compact: true,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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
