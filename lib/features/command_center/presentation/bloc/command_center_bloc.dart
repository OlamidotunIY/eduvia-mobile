import 'dart:async';

import 'package:dio/dio.dart';
import 'package:eduvia_mobile/features/command_center/data/datasources/command_center_remote_data_source.dart';
import 'package:eduvia_mobile/features/command_center/domain/entities/command_center_entities.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class CommandCenterEvent {
  const CommandCenterEvent();
}

final class CommandCenterInitRequested extends CommandCenterEvent {
  const CommandCenterInitRequested(this.orgId);
  final String orgId;
}

final class CommandCenterThreadSelected extends CommandCenterEvent {
  const CommandCenterThreadSelected(this.conversationId);
  final String conversationId;
}

final class CommandCenterNewChatRequested extends CommandCenterEvent {
  const CommandCenterNewChatRequested();
}

final class CommandCenterEffortChanged extends CommandCenterEvent {
  const CommandCenterEffortChanged(this.effort);
  final AiEffort effort;
}

final class CommandCenterPromptSubmitted extends CommandCenterEvent {
  const CommandCenterPromptSubmitted(this.prompt);
  final String prompt;
}

final class CommandCenterStopRequested extends CommandCenterEvent {
  const CommandCenterStopRequested();
}

final class CommandCenterProposalDecided extends CommandCenterEvent {
  const CommandCenterProposalDecided({
    required this.proposalId,
    required this.approve,
  });

  final String proposalId;
  final bool approve;
}

final class CommandCenterArchiveThreadRequested extends CommandCenterEvent {
  const CommandCenterArchiveThreadRequested(this.conversationId);
  final String conversationId;
}

@immutable
class CommandCenterState {
  const CommandCenterState({
    this.orgId,
    this.isLoadingThreads = false,
    this.isLoadingDetail = false,
    this.isGenerating = false,
    this.threads = const [],
    this.activeThreadId,
    this.messages = const [],
    this.pendingProposals = const [],
    this.streamingText = '',
    this.statusLabel,
    this.activeTools = const [],
    this.effort = AiEffort.medium,
    this.restoredDraft,
    this.restoredDraftNonce = 0,
    this.errorMessage,
  });

  final String? orgId;
  final bool isLoadingThreads;
  final bool isLoadingDetail;
  final bool isGenerating;
  final List<AiThreadSummary> threads;
  final String? activeThreadId;
  final List<AiThreadMessage> messages;
  final List<AiProposal> pendingProposals;
  final String streamingText;
  final String? statusLabel;
  final List<String> activeTools;
  final AiEffort effort;
  final String? restoredDraft;
  final int restoredDraftNonce;
  final String? errorMessage;

  CommandCenterState copyWith({
    String? orgId,
    bool? isLoadingThreads,
    bool? isLoadingDetail,
    bool? isGenerating,
    List<AiThreadSummary>? threads,
    String? activeThreadId,
    bool clearActiveThread = false,
    List<AiThreadMessage>? messages,
    List<AiProposal>? pendingProposals,
    String? streamingText,
    String? statusLabel,
    bool clearStatusLabel = false,
    List<String>? activeTools,
    AiEffort? effort,
    String? restoredDraft,
    int? restoredDraftNonce,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CommandCenterState(
      orgId: orgId ?? this.orgId,
      isLoadingThreads: isLoadingThreads ?? this.isLoadingThreads,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isGenerating: isGenerating ?? this.isGenerating,
      threads: threads ?? this.threads,
      activeThreadId:
          clearActiveThread ? null : (activeThreadId ?? this.activeThreadId),
      messages: messages ?? this.messages,
      pendingProposals: pendingProposals ?? this.pendingProposals,
      streamingText: streamingText ?? this.streamingText,
      statusLabel: clearStatusLabel ? null : (statusLabel ?? this.statusLabel),
      activeTools: activeTools ?? this.activeTools,
      effort: effort ?? this.effort,
      restoredDraft: restoredDraft ?? this.restoredDraft,
      restoredDraftNonce: restoredDraftNonce ?? this.restoredDraftNonce,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class CommandCenterBloc extends Bloc<CommandCenterEvent, CommandCenterState> {
  CommandCenterBloc(this._remote) : super(const CommandCenterState()) {
    on<CommandCenterInitRequested>(_onInit);
    on<CommandCenterThreadSelected>(_onSelectThread);
    on<CommandCenterNewChatRequested>(_onNewChat);
    on<CommandCenterEffortChanged>(_onEffortChanged);
    on<CommandCenterPromptSubmitted>(_onPromptSubmitted);
    on<CommandCenterStopRequested>(_onStop);
    on<CommandCenterProposalDecided>(_onProposalDecided);
    on<CommandCenterArchiveThreadRequested>(_onArchiveThread);
  }

  final CommandCenterRemoteDataSource _remote;
  CancelToken? _activeCancelToken;
  String? _lastSubmittedPrompt;

  Future<void> _onInit(
    CommandCenterInitRequested event,
    Emitter<CommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        orgId: event.orgId,
        isLoadingThreads: true,
        clearError: true,
      ),
    );
    try {
      final list = await _remote.listConversations(event.orgId);
      emit(state.copyWith(isLoadingThreads: false, threads: list));
    } catch (err) {
      emit(
        state.copyWith(
          isLoadingThreads: false,
          errorMessage: 'Failed to load AI conversations: $err',
        ),
      );
    }
  }

  Future<void> _onSelectThread(
    CommandCenterThreadSelected event,
    Emitter<CommandCenterState> emit,
  ) async {
    final orgId = state.orgId;
    if (orgId == null) return;
    emit(
      state.copyWith(
        activeThreadId: event.conversationId,
        isLoadingDetail: true,
        streamingText: '',
        activeTools: const [],
        clearStatusLabel: true,
        clearError: true,
      ),
    );
    try {
      final detail = await _remote.getConversationDetail(
        orgId,
        event.conversationId,
      );
      emit(
        state.copyWith(
          isLoadingDetail: false,
          messages: detail.messages,
          pendingProposals: detail.proposals,
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isLoadingDetail: false,
          errorMessage: 'Could not load conversation: $err',
        ),
      );
    }
  }

  void _onNewChat(
    CommandCenterNewChatRequested event,
    Emitter<CommandCenterState> emit,
  ) {
    _activeCancelToken?.cancel();
    _activeCancelToken = null;
    emit(
      state.copyWith(
        clearActiveThread: true,
        messages: const [],
        pendingProposals: const [],
        streamingText: '',
        activeTools: const [],
        isGenerating: false,
        clearStatusLabel: true,
        clearError: true,
      ),
    );
  }

  void _onEffortChanged(
    CommandCenterEffortChanged event,
    Emitter<CommandCenterState> emit,
  ) {
    emit(state.copyWith(effort: event.effort));
  }

  Future<void> _onPromptSubmitted(
    CommandCenterPromptSubmitted event,
    Emitter<CommandCenterState> emit,
  ) async {
    final orgId = state.orgId;
    final trimmed = event.prompt.trim();
    if (orgId == null || trimmed.isEmpty || state.isGenerating) return;

    _lastSubmittedPrompt = trimmed;
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    final optimisticUser = AiThreadMessage(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      role: 'user',
      content: trimmed,
      createdAt: DateTime.now(),
    );

    emit(
      state.copyWith(
        isGenerating: true,
        messages: [...state.messages, optimisticUser],
        streamingText: '',
        statusLabel: 'Thinking…',
        activeTools: const [],
        clearError: true,
      ),
    );

    try {
      var convId = state.activeThreadId;
      if (convId == null) {
        final created = await _remote.createConversation(orgId);
        convId = created.id;
        emit(
          state.copyWith(
            activeThreadId: convId,
            threads: [created, ...state.threads],
          ),
        );
      }

      var accumulated = '';
      final tools = <String>[];
      final proposals = List<AiProposal>.from(state.pendingProposals);

      await for (final evt in _remote.streamMessage(
        orgId: orgId,
        conversationId: convId,
        message: trimmed,
        effort: state.effort,
        cancelToken: cancelToken,
      )) {
        if (evt.event == 'status') {
          final label =
              evt.data['message']?.toString() ??
              evt.data['status']?.toString() ??
              'Working…';
          emit(state.copyWith(statusLabel: label));
        } else if (evt.event == 'delta') {
          final delta =
              evt.data['delta']?.toString() ??
              evt.data['text']?.toString() ??
              '';
          if (delta.isNotEmpty) {
            accumulated += delta;
            emit(state.copyWith(streamingText: accumulated));
          }
        } else if (evt.event == 'tool') {
          final tool =
              evt.data['toolName']?.toString() ?? evt.data['name']?.toString();
          if (tool != null && !tools.contains(tool)) {
            tools.add(tool);
            emit(state.copyWith(activeTools: List<String>.from(tools)));
          }
        } else if (evt.event == 'proposal' && evt.data['proposal'] is Map) {
          final p = AiProposal.fromJson(
            Map<String, dynamic>.from(evt.data['proposal'] as Map),
          );
          if (!proposals.any((e) => e.id == p.id)) {
            proposals.insert(0, p);
            emit(
              state.copyWith(pendingProposals: List<AiProposal>.from(proposals)),
            );
          }
        } else if (evt.event == 'error') {
          emit(
            state.copyWith(
              errorMessage:
                  evt.data['message']?.toString() ?? 'AI assistant error.',
            ),
          );
        }
      }

      // Reload persisted turn from server so messages & proposals stay exact
      final detail = await _remote.getConversationDetail(orgId, convId);
      emit(
        state.copyWith(
          isGenerating: false,
          streamingText: '',
          clearStatusLabel: true,
          messages: detail.messages,
          pendingProposals: detail.proposals,
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        return;
      }
      emit(
        state.copyWith(
          isGenerating: false,
          streamingText: '',
          clearStatusLabel: true,
          errorMessage: e.message ?? 'Failed to reach Eduvia AI.',
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isGenerating: false,
          streamingText: '',
          clearStatusLabel: true,
          errorMessage: 'Failed to send message: $err',
        ),
      );
    } finally {
      _activeCancelToken = null;
    }
  }

  void _onStop(
    CommandCenterStopRequested event,
    Emitter<CommandCenterState> emit,
  ) {
    _activeCancelToken?.cancel('Stopped by user');
    _activeCancelToken = null;

    // Revert the last optimistic user message back into the composer for editing
    final draft = _lastSubmittedPrompt;
    final trimmedMsgs = List<AiThreadMessage>.from(state.messages);
    if (trimmedMsgs.isNotEmpty && trimmedMsgs.last.id.startsWith('local-')) {
      trimmedMsgs.removeLast();
    }

    emit(
      state.copyWith(
        isGenerating: false,
        streamingText: '',
        clearStatusLabel: true,
        messages: trimmedMsgs,
        restoredDraft: draft,
        restoredDraftNonce: state.restoredDraftNonce + 1,
      ),
    );
  }

  Future<void> _onProposalDecided(
    CommandCenterProposalDecided event,
    Emitter<CommandCenterState> emit,
  ) async {
    final orgId = state.orgId;
    if (orgId == null) return;

    // Immediately remove the proposal card from UI on decision
    final remaining = state.pendingProposals
        .where((p) => p.id != event.proposalId)
        .toList(growable: false);
    emit(
      state.copyWith(
        pendingProposals: remaining,
        statusLabel: event.approve ? 'Executing approved action…' : null,
      ),
    );

    try {
      if (event.approve) {
        await _remote.approveProposal(orgId, event.proposalId);
      } else {
        await _remote.rejectProposal(orgId, event.proposalId);
      }
      final convId = state.activeThreadId;
      if (convId != null) {
        final detail = await _remote.getConversationDetail(orgId, convId);
        emit(
          state.copyWith(
            clearStatusLabel: true,
            messages: detail.messages,
            pendingProposals: detail.proposals,
          ),
        );
      } else {
        emit(state.copyWith(clearStatusLabel: true));
      }
    } catch (err) {
      emit(
        state.copyWith(
          clearStatusLabel: true,
          errorMessage: 'Action failed: $err',
        ),
      );
    }
  }

  Future<void> _onArchiveThread(
    CommandCenterArchiveThreadRequested event,
    Emitter<CommandCenterState> emit,
  ) async {
    final orgId = state.orgId;
    if (orgId == null) return;
    try {
      await _remote.archiveConversation(orgId, event.conversationId);
      final remaining = state.threads
          .where((t) => t.id != event.conversationId)
          .toList(growable: false);
      final wasActive = state.activeThreadId == event.conversationId;
      emit(
        state.copyWith(
          threads: remaining,
          clearActiveThread: wasActive,
          messages: wasActive ? const [] : state.messages,
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _activeCancelToken?.cancel();
    return super.close();
  }
}
