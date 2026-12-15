import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/command_center/presentation/bloc/command_center_bloc.dart';
import 'package:flutter/material.dart';

/// Conversation history drawer / sidebar for Command Center with search,
/// New Chat button, and clean rounded thread cards.
class CommandCenterHistorySidebar extends StatefulWidget {
  const CommandCenterHistorySidebar({
    super.key,
    required this.state,
    required this.onNewChat,
    required this.onSelectThread,
    required this.onArchiveThread,
  });

  final CommandCenterState state;
  final VoidCallback onNewChat;
  final ValueChanged<String> onSelectThread;
  final ValueChanged<String> onArchiveThread;

  @override
  State<CommandCenterHistorySidebar> createState() =>
      _CommandCenterHistorySidebarState();
}

class _CommandCenterHistorySidebarState
    extends State<CommandCenterHistorySidebar> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final state = widget.state;
    final q = _query.trim().toLowerCase();
    final threads = q.isEmpty
        ? state.threads
        : state.threads
            .where((t) => t.title.toLowerCase().contains(q))
            .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: pallet.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 17,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Conversations',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'New chat',
                onPressed: widget.onNewChat,
                icon: Icon(Icons.edit_square, size: 19, color: pallet.primary),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search history…',
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              isDense: true,
              filled: true,
              fillColor: pallet.muted.withValues(alpha: 0.55),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: state.isLoadingThreads && state.threads.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : threads.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          q.isEmpty
                              ? 'No conversations yet.\nStart a new chat to begin.'
                              : 'No matching chats.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 20),
                      itemCount: threads.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final t = threads[index];
                        final selected = t.id == state.activeThreadId;
                        return InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          onTap: () => widget.onSelectThread(t.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? pallet.primary.withValues(alpha: 0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 13.5,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? pallet.primary
                                          : pallet.foreground,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Archive',
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints(
                                    minWidth: 28,
                                    minHeight: 28,
                                  ),
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    Icons.archive_outlined,
                                    size: 16,
                                    color: pallet.mutedForeground,
                                  ),
                                  onPressed: () => widget.onArchiveThread(t.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
