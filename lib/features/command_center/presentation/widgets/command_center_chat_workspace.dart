import 'package:eduvia_mobile/core/common/widgets/eduvia_chat_bubble.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_banner.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/command_center/presentation/bloc/command_center_bloc.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_composer.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_empty_state.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_proposal_card.dart';
import 'package:flutter/material.dart';

/// Main chat workspace section of the Command Center page.
class CommandCenterChatWorkspace extends StatelessWidget {
  const CommandCenterChatWorkspace({
    super.key,
    required this.state,
    required this.firstName,
    required this.isExpanded,
    required this.promptController,
    required this.scrollController,
    required this.onOpenDrawer,
    required this.onNewChat,
    required this.onSendPrompt,
    required this.onQuickPrompt,
    required this.onStop,
    required this.onEffortChanged,
    required this.onDecideProposal,
  });

  final CommandCenterState state;
  final String firstName;
  final bool isExpanded;
  final TextEditingController promptController;
  final ScrollController scrollController;
  final VoidCallback onOpenDrawer;
  final VoidCallback onNewChat;
  final VoidCallback onSendPrompt;
  final ValueChanged<String> onQuickPrompt;
  final VoidCallback onStop;
  final ValueChanged<dynamic> onEffortChanged;
  final void Function(String proposalId, bool approve) onDecideProposal;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Column(
      children: [
        // Workspace header bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: pallet.card,
            border: Border(bottom: BorderSide(color: pallet.surfaceSubtle)),
          ),
          child: Row(
            children: [
              if (!isExpanded)
                IconButton(
                  tooltip: 'Conversation history',
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: onOpenDrawer,
                ),
              Icon(Icons.auto_awesome_rounded, size: 18, color: pallet.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Command Center',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: 'New conversation',
                icon: const Icon(Icons.edit_square, size: 20),
                onPressed: onNewChat,
              ),
            ],
          ),
        ),

        if (state.errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: EduviaErrorBanner(message: state.errorMessage!),
          ),

        // Conversation message stream or quick-prompt empty state
        Expanded(
          child: state.isLoadingDetail
              ? const Center(child: CircularProgressIndicator())
              : state.messages.isEmpty && !state.isGenerating
                  ? CommandCenterEmptyState(
                      firstName: firstName,
                      onSelectPrompt: onQuickPrompt,
                    )
                  : ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final msg in state.messages)
                          EduviaChatBubble(
                            content: msg.content,
                            isMine: msg.isUser,
                            selectable: true,
                          ),
                        if (state.activeTools.isNotEmpty ||
                            state.statusLabel != null)
                          CommandCenterToolStatusPill(
                            statusLabel: state.statusLabel,
                            tools: state.activeTools,
                          ),
                        if (state.streamingText.isNotEmpty)
                          EduviaChatBubble(
                            content: state.streamingText,
                            isMine: false,
                            selectable: true,
                          ),
                        for (final proposal in state.pendingProposals)
                          CommandCenterProposalCard(
                            proposal: proposal,
                            onApprove: () => onDecideProposal(proposal.id, true),
                            onDeny: () => onDecideProposal(proposal.id, false),
                          ),
                      ],
                    ),
        ),

        // Bottom prompt composer
        CommandCenterComposer(
          controller: promptController,
          effort: state.effort,
          isGenerating: state.isGenerating,
          onEffortChanged: (e) => onEffortChanged(e),
          onSend: onSendPrompt,
          onStop: onStop,
        ),
      ],
    );
  }
}
