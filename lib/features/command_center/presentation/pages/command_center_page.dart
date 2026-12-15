import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/command_center/domain/entities/command_center_entities.dart';
import 'package:eduvia_mobile/features/command_center/presentation/bloc/command_center_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Teacher Command Center page mirroring `eduvia-web`'s CommandCenterPage:
/// - Tablets (`>= 840dp`): Persistent left Conversation History sidebar + Chat Workspace.
/// - Phones (`< 840dp`): Full-screen Chat Workspace with slide-over History drawer.
class CommandCenterPage extends StatefulWidget {
  const CommandCenterPage({super.key});

  @override
  State<CommandCenterPage> createState() => _CommandCenterPageState();
}

class _CommandCenterPageState extends State<CommandCenterPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _promptController = TextEditingController();
  final _scrollController = ScrollController();

  CommandCenterBloc? _bloc;
  String? _loadedOrgId;
  int _lastDraftNonce = 0;

  @override
  void dispose() {
    _promptController.dispose();
    _scrollController.dispose();
    _bloc?.close();
    super.dispose();
  }

  CommandCenterBloc _ensureBloc(User? user) {
    final bloc = _bloc ??= sl<CommandCenterBloc>();
    final orgId = user?.activeOrganizationId;
    if (orgId != null && orgId.isNotEmpty && _loadedOrgId != orgId) {
      _loadedOrgId = orgId;
      bloc.add(CommandCenterInitRequested(orgId));
    }
    return bloc;
  }

  void _sendPrompt(CommandCenterBloc bloc) {
    final text = _promptController.text.trim();
    if (text.isEmpty) return;
    _promptController.clear();
    bloc.add(CommandCenterPromptSubmitted(text));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) {
      final s = cubit.state;
      return s is AppUserAuthenticated ? s.user : null;
    });
    final bloc = _ensureBloc(user);
    final isExpanded = context.isExpanded;
    final pallet = context.pallet;

    return BlocProvider.value(
      value: bloc,
      child: BlocConsumer<CommandCenterBloc, CommandCenterState>(
        listener: (context, state) {
          if (state.restoredDraftNonce != _lastDraftNonce &&
              state.restoredDraft != null) {
            _lastDraftNonce = state.restoredDraftNonce;
            _promptController.text = state.restoredDraft!;
            _promptController.selection = TextSelection.fromPosition(
              TextPosition(offset: _promptController.text.length),
            );
          }
        },
        builder: (context, state) {
          final historyPane = _HistorySidebar(
            state: state,
            onNewChat: () {
              bloc.add(const CommandCenterNewChatRequested());
              if (!isExpanded) {
                Navigator.of(context).maybePop();
              }
            },
            onSelectThread: (id) {
              bloc.add(CommandCenterThreadSelected(id));
              if (!isExpanded) {
                Navigator.of(context).maybePop();
              }
            },
            onArchiveThread: (id) =>
                bloc.add(CommandCenterArchiveThreadRequested(id)),
          );

          final chatWorkspace = Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: pallet.card,
                  border: Border(
                    bottom: BorderSide(color: pallet.surfaceSubtle),
                  ),
                ),
                child: Row(
                  children: [
                    if (!isExpanded)
                      IconButton(
                        tooltip: 'Conversation history',
                        icon: const Icon(Icons.menu_rounded),
                        onPressed: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                      ),
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: pallet.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Command Center',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      tooltip: 'New conversation',
                      icon: const Icon(Icons.edit_square, size: 20),
                      onPressed: () =>
                          bloc.add(const CommandCenterNewChatRequested()),
                    ),
                  ],
                ),
              ),

              if (state.errorMessage != null)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 12,
                    ),
                  ),
                ),

              // Thread or Empty State
              Expanded(
                child: state.isLoadingDetail
                    ? const Center(child: CircularProgressIndicator())
                    : state.messages.isEmpty && !state.isGenerating
                        ? _EmptyPromptState(
                            firstName: user?.firstName ?? 'Teacher',
                            onSelectPrompt: (p) {
                              _promptController.text = p;
                              _sendPrompt(bloc);
                            },
                          )
                        : ListView(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                            children: [
                              for (final msg in state.messages)
                                _MessageBubble(message: msg),
                              if (state.activeTools.isNotEmpty ||
                                  state.statusLabel != null)
                                _ToolStatusPill(
                                  statusLabel: state.statusLabel,
                                  tools: state.activeTools,
                                ),
                              if (state.streamingText.isNotEmpty)
                                _MessageBubble(
                                  message: AiThreadMessage(
                                    id: 'streaming',
                                    role: 'assistant',
                                    content: state.streamingText,
                                    createdAt: DateTime.now(),
                                  ),
                                ),
                              for (final proposal in state.pendingProposals)
                                _ProposalApprovalCard(
                                  proposal: proposal,
                                  onApprove: () => bloc.add(
                                    CommandCenterProposalDecided(
                                      proposalId: proposal.id,
                                      approve: true,
                                    ),
                                  ),
                                  onDeny: () => bloc.add(
                                    CommandCenterProposalDecided(
                                      proposalId: proposal.id,
                                      approve: false,
                                    ),
                                  ),
                                ),
                            ],
                          ),
              ),

              // Mobile-adapted Command Center Composer
              _CommandCenterComposer(
                controller: _promptController,
                effort: state.effort,
                isGenerating: state.isGenerating,
                onEffortChanged: (e) =>
                    bloc.add(CommandCenterEffortChanged(e)),
                onSend: () => _sendPrompt(bloc),
                onStop: () => bloc.add(const CommandCenterStopRequested()),
              ),
            ],
          );

          return Scaffold(
            key: _scaffoldKey,
            drawer: isExpanded
                ? null
                : Drawer(
                    child: SafeArea(child: historyPane),
                  ),
            body: SafeArea(
              child: isExpanded
                  ? Row(
                      children: [
                        SizedBox(
                          width: 272,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: pallet.surfaceSubtle),
                              ),
                            ),
                            child: historyPane,
                          ),
                        ),
                        Expanded(child: chatWorkspace),
                      ],
                    )
                  : chatWorkspace,
            ),
          );
        },
      ),
    );
  }
}

class _HistorySidebar extends StatelessWidget {
  const _HistorySidebar({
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

class _EmptyPromptState extends StatelessWidget {
  const _EmptyPromptState({
    required this.firstName,
    required this.onSelectPrompt,
  });

  final String firstName;
  final ValueChanged<String> onSelectPrompt;

  static const _quickPrompts = [
    'Show my upcoming lessons for today',
    'Create a new 1-on-1 Mathematics classroom',
    'List all my active classrooms',
    'Help me prepare a lesson plan for Grade 10 Algebra',
  ];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: pallet.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 26,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Hello, $firstName',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Ask Eduvia AI to manage classrooms, schedule lessons, or plan curriculum.',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final prompt in _quickPrompts)
                    ActionChip(
                      label: Text(
                        prompt,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () => onSelectPrompt(prompt),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final AiThreadMessage message;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 580),
        decoration: BoxDecoration(
          color: isUser ? pallet.primary : pallet.card,
          borderRadius: BorderRadius.circular(14),
          border: isUser ? null : Border.all(color: pallet.surfaceSubtle),
        ),
        child: SelectableText(
          message.content,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: isUser ? Colors.white : pallet.foreground,
          ),
        ),
      ),
    );
  }
}

class _ToolStatusPill extends StatelessWidget {
  const _ToolStatusPill({this.statusLabel, required this.tools});
  final String? statusLabel;
  final List<String> tools;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: pallet.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tools.isNotEmpty
                  ? '${statusLabel ?? 'Running'} · ${tools.join(', ')}'
                  : (statusLabel ?? 'Working…'),
              style: TextStyle(
                fontSize: 12,
                color: pallet.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProposalApprovalCard extends StatelessWidget {
  const _ProposalApprovalCard({
    required this.proposal,
    required this.onApprove,
    required this.onDeny,
  });

  final AiProposal proposal;
  final VoidCallback onApprove;
  final VoidCallback onDeny;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final title = proposal.toolName
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pallet.primary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 18, color: pallet.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${proposal.riskLevel.toUpperCase()} RISK',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          if (proposal.humanSummary.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              proposal.humanSummary,
              style: TextStyle(fontSize: 12.5, color: pallet.mutedForeground),
            ),
          ],
          if (proposal.arguments.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in proposal.arguments.entries)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pallet.surfaceSubtle.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entry.key}: ${entry.value}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: onDeny,
                child: const Text('Deny'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onApprove,
                child: const Text('Approve'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommandCenterComposer extends StatelessWidget {
  const _CommandCenterComposer({
    required this.controller,
    required this.effort,
    required this.isGenerating,
    required this.onEffortChanged,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final AiEffort effort;
  final bool isGenerating;
  final ValueChanged<AiEffort> onEffortChanged;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: pallet.card,
        border: Border(top: BorderSide(color: pallet.surfaceSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            minLines: 1,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: 'Ask or instruct Eduvia AI...',
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              PopupMenuButton<AiEffort>(
                initialValue: effort,
                onSelected: onEffortChanged,
                itemBuilder: (_) => [
                  for (final e in AiEffort.values)
                    PopupMenuItem(value: e, child: Text('${e.label} effort')),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: pallet.surfaceSubtle.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        effort.label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (isGenerating)
                IconButton.filled(
                  tooltip: 'Stop & edit prompt',
                  onPressed: onStop,
                  style: IconButton.styleFrom(
                    backgroundColor: pallet.foreground,
                    foregroundColor: pallet.card,
                  ),
                  icon: const Icon(Icons.stop_rounded, size: 18),
                )
              else
                IconButton.filled(
                  tooltip: 'Send',
                  onPressed: onSend,
                  icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
