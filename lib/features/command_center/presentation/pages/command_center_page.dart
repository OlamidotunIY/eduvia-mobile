import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/command_center/domain/entities/command_center_entities.dart';
import 'package:eduvia_mobile/features/command_center/presentation/bloc/command_center_bloc.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_chat_workspace.dart';
import 'package:eduvia_mobile/features/command_center/presentation/widgets/command_center_history_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Teacher Command Center page:
/// - Renders [CommandCenterHistorySidebar] (persistent on tablets, drawer on phones)
///   and [CommandCenterChatWorkspace] (message stream, tool status, proposals, composer).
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
          // 1. Conversation History Section
          final historyPane = CommandCenterHistorySidebar(
            state: state,
            onNewChat: () {
              bloc.add(const CommandCenterNewChatRequested());
              if (!isExpanded) Navigator.of(context).maybePop();
            },
            onSelectThread: (id) {
              bloc.add(CommandCenterThreadSelected(id));
              if (!isExpanded) Navigator.of(context).maybePop();
            },
            onArchiveThread: (id) =>
                bloc.add(CommandCenterArchiveThreadRequested(id)),
          );

          // 2. Chat Workspace Section
          final chatWorkspace = CommandCenterChatWorkspace(
            state: state,
            firstName: user?.firstName ?? 'Teacher',
            isExpanded: isExpanded,
            promptController: _promptController,
            scrollController: _scrollController,
            onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
            onNewChat: () => bloc.add(const CommandCenterNewChatRequested()),
            onSendPrompt: () => _sendPrompt(bloc),
            onQuickPrompt: (p) {
              _promptController.text = p;
              _sendPrompt(bloc);
            },
            onStop: () => bloc.add(const CommandCenterStopRequested()),
            onEffortChanged: (e) =>
                bloc.add(CommandCenterEffortChanged(e as AiEffort)),
            onDecideProposal: (proposalId, approve) => bloc.add(
              CommandCenterProposalDecided(
                proposalId: proposalId,
                approve: approve,
              ),
            ),
          );

          return Scaffold(
            key: _scaffoldKey,
            drawer: isExpanded
                ? null
                : Drawer(
                    backgroundColor: pallet.card,
                    child: SafeArea(child: historyPane),
                  ),
            body: isExpanded
                ? Row(
                    children: [
                      SizedBox(
                        width: 272,
                        child: Container(
                          decoration: BoxDecoration(
                            color: pallet.card,
                            border: Border(
                              right: BorderSide(color: pallet.border),
                            ),
                          ),
                          child: SafeArea(child: historyPane),
                        ),
                      ),
                      Expanded(child: chatWorkspace),
                    ],
                  )
                : chatWorkspace,
          );
        },
      ),
    );
  }
}
