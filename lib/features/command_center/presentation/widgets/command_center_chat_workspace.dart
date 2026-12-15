import 'package:eduvia_mobile/core/common/widgets/eduvia_chat_bubble.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_banner.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/features/command_center/presentation/bloc/command_center_bloc.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_composer.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_empty_state.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_proposal_card.dart';
import 'package:flutter/material.dart';

/// Main chat workspace section of the Command Center page using the unified
/// [EduviaHeader], welcome state, message stream, and floating carded composer.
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
    final activeTitle = state.threads
        .where((t) => t.id == state.activeThreadId)
        .map((t) => t.title)
        .firstOrNull;

    return Column(
      children: [
        EduviaHeader(
          title: activeTitle ?? 'Command Center',
          subtitle: activeTitle != null ? 'Command Center' : 'Eduvia AI',
          showBottomBorder: true,
          leadingAction: isExpanded
              ? null
              : EduviaHeaderIconAction(
                  icon: Icons.menu_rounded,
                  tooltip: 'Conversation history',
                  onPressed: onOpenDrawer,
                ),
          actions: [
            EduviaHeaderIconAction(
              icon: Icons.edit_square,
              tooltip: 'New conversation',
              onPressed: onNewChat,
            ),
          ],
        ),

        if (state.errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: EduviaErrorBanner(message: state.errorMessage!),
          ),

        // Conversation message stream or quick-prompt welcome state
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
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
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
                            onApprove: () =>
                                onDecideProposal(proposal.id, true),
                            onDeny: () => onDecideProposal(proposal.id, false),
                          ),
                      ],
                    ),
        ),

        // Floating carded prompt composer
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
