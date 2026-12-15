import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/command_center/presentation/bloc/command_center_bloc.dart';
import 'package:flutter/material.dart';

/// Conversation history sidebar / drawer list for the Teacher Command Center.
class CommandCenterHistorySidebar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            onPressed: onNewChat,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('New Chat'),
          ),
        ),
        Divider(height: 1, color: pallet.surfaceSubtle),
        Expanded(
          child: state.isLoadingThreads && state.threads.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : state.threads.isEmpty
                  ? Center(
                      child: Text(
                        'No conversations yet',
                        style: TextStyle(
                          fontSize: 12,
                          color: pallet.mutedForeground,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: state.threads.length,
                      itemBuilder: (context, index) {
                        final t = state.threads[index];
                        final selected = t.id == state.activeThreadId;
                        return ListTile(
                          dense: true,
                          selected: selected,
                          selectedTileColor:
                              pallet.primary.withValues(alpha: 0.1),
                          title: Text(
                            t.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Archive',
                            icon: Icon(
                              Icons.archive_outlined,
                              size: 16,
                              color: pallet.mutedForeground,
                            ),
                            onPressed: () => onArchiveThread(t.id),
                          ),
                          onTap: () => onSelectThread(t.id),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
