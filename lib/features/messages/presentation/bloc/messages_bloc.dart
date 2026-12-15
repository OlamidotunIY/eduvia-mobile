import 'dart:async';

import 'package:eduvia_mobile/features/messages/data/datasources/messages_realtime_data_source.dart';
import 'package:eduvia_mobile/features/messages/data/datasources/messages_remote_data_source.dart';
import 'package:eduvia_mobile/features/messages/domain/entities/message_entities.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
sealed class MessagesEvent {
  const MessagesEvent();
}

final class MessagesLoadRequested extends MessagesEvent {
  const MessagesLoadRequested({this.orgId});
  final String? orgId;
}

final class MessagesSearchChanged extends MessagesEvent {
  const MessagesSearchChanged(this.query);
  final String query;
}

final class MessagesConversationSelected extends MessagesEvent {
  const MessagesConversationSelected(this.conversationId);
  final String conversationId;
}

final class MessagesSendRequested extends MessagesEvent {
  const MessagesSendRequested({
    required this.conversationId,
    required this.senderId,
    required this.content,
  });

  final String conversationId;
  final String senderId;
  final String content;
}

final class _MessagesRealtimeReceived extends MessagesEvent {
  const _MessagesRealtimeReceived(this.message);
  final ChatMessage message;
}

@immutable
class MessagesState {
  const MessagesState({
    this.isLoadingList = false,
    this.isLoadingRoom = false,
    this.isSending = false,
    this.conversations = const [],
    this.searchQuery = '',
    this.selectedConversationId,
    this.messagesByConversation = const {},
    this.errorMessage,
  });

  final bool isLoadingList;
  final bool isLoadingRoom;
  final bool isSending;
  final List<ChatConversation> conversations;
  final String searchQuery;
  final String? selectedConversationId;
  final Map<String, List<ChatMessage>> messagesByConversation;
  final String? errorMessage;

  List<ChatConversation> get filteredConversations {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return conversations;
    return conversations
        .where(
          (c) =>
              c.title.toLowerCase().contains(q) ||
              (c.lastMessagePreview?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);
  }

  ChatConversation? get selectedConversation {
    if (selectedConversationId == null) return null;
    for (final c in conversations) {
      if (c.id == selectedConversationId) return c;
    }
    return null;
  }

  List<ChatMessage> get activeMessages => selectedConversationId == null
      ? const []
      : (messagesByConversation[selectedConversationId!] ?? const []);

  MessagesState copyWith({
    bool? isLoadingList,
    bool? isLoadingRoom,
    bool? isSending,
    List<ChatConversation>? conversations,
    String? searchQuery,
    String? selectedConversationId,
    Map<String, List<ChatMessage>>? messagesByConversation,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MessagesState(
      isLoadingList: isLoadingList ?? this.isLoadingList,
      isLoadingRoom: isLoadingRoom ?? this.isLoadingRoom,
      isSending: isSending ?? this.isSending,
      conversations: conversations ?? this.conversations,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedConversationId:
          selectedConversationId ?? this.selectedConversationId,
      messagesByConversation:
          messagesByConversation ?? this.messagesByConversation,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  MessagesBloc({
    required MessagesRemoteDataSource remote,
    required MessagesRealtimeDataSource realtime,
  }) : _remote = remote,
       _realtime = realtime,
       super(const MessagesState()) {
    on<MessagesLoadRequested>(_onLoad);
    on<MessagesSearchChanged>(_onSearch);
    on<MessagesConversationSelected>(_onSelectConversation);
    on<MessagesSendRequested>(_onSend);
    on<_MessagesRealtimeReceived>(_onRealtimeReceived);

    _sub = _realtime.incomingMessageStream.listen(
      (msg) => add(_MessagesRealtimeReceived(msg)),
    );
  }

  final MessagesRemoteDataSource _remote;
  final MessagesRealtimeDataSource _realtime;
  StreamSubscription<ChatMessage>? _sub;

  Future<void> _onLoad(
    MessagesLoadRequested event,
    Emitter<MessagesState> emit,
  ) async {
    emit(state.copyWith(isLoadingList: true, clearError: true));
    unawaited(_realtime.connect());
    try {
      final list = await _remote.listConversations(orgId: event.orgId);
      emit(state.copyWith(isLoadingList: false, conversations: list));
    } catch (err) {
      emit(
        state.copyWith(
          isLoadingList: false,
          errorMessage: 'Failed to load conversations: $err',
        ),
      );
    }
  }

  void _onSearch(MessagesSearchChanged event, Emitter<MessagesState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onSelectConversation(
    MessagesConversationSelected event,
    Emitter<MessagesState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedConversationId: event.conversationId,
        isLoadingRoom: true,
        clearError: true,
      ),
    );
    _realtime.joinConversation(event.conversationId);
    unawaited(_remote.markRead(event.conversationId));

    try {
      final msgs = await _remote.getConversationMessages(event.conversationId);
      final updatedMap = Map<String, List<ChatMessage>>.from(
        state.messagesByConversation,
      )..[event.conversationId] = msgs;
      final updatedList = state.conversations
          .map(
            (c) =>
                c.id == event.conversationId ? c.copyWith(unreadCount: 0) : c,
          )
          .toList(growable: false);

      emit(
        state.copyWith(
          isLoadingRoom: false,
          conversations: updatedList,
          messagesByConversation: updatedMap,
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isLoadingRoom: false,
          errorMessage: 'Could not load messages: $err',
        ),
      );
    }
  }

  Future<void> _onSend(
    MessagesSendRequested event,
    Emitter<MessagesState> emit,
  ) async {
    final trimmed = event.content.trim();
    if (trimmed.isEmpty) return;

    final optimistic = ChatMessage(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: event.conversationId,
      senderId: event.senderId,
      content: trimmed,
      createdAt: DateTime.now(),
      isPending: true,
    );

    final prevMsgs =
        state.messagesByConversation[event.conversationId] ?? const [];
    final optimisticMap = Map<String, List<ChatMessage>>.from(
      state.messagesByConversation,
    )..[event.conversationId] = [...prevMsgs, optimistic];

    emit(
      state.copyWith(
        isSending: true,
        messagesByConversation: optimisticMap,
        clearError: true,
      ),
    );

    try {
      final saved = await _remote.sendMessage(
        conversationId: event.conversationId,
        content: trimmed,
      );
      final current =
          state.messagesByConversation[event.conversationId] ?? const [];
      final replaced = current
          .where((m) => m.id != optimistic.id && m.id != saved.id)
          .toList()
        ..add(saved);
      final nextMap = Map<String, List<ChatMessage>>.from(
        state.messagesByConversation,
      )..[event.conversationId] = replaced;

      final nextConvs = state.conversations
          .map(
            (c) => c.id == event.conversationId
                ? c.copyWith(
                    lastMessagePreview: saved.content,
                    lastMessageAt: saved.createdAt,
                  )
                : c,
          )
          .toList(growable: false);

      emit(
        state.copyWith(
          isSending: false,
          conversations: nextConvs,
          messagesByConversation: nextMap,
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          isSending: false,
          errorMessage: 'Failed to send message: $err',
        ),
      );
    }
  }

  void _onRealtimeReceived(
    _MessagesRealtimeReceived event,
    Emitter<MessagesState> emit,
  ) {
    final msg = event.message;
    final existing = state.messagesByConversation[msg.conversationId] ?? const [];
    if (existing.any((m) => m.id == msg.id)) return;

    final nextMap = Map<String, List<ChatMessage>>.from(
      state.messagesByConversation,
    )..[msg.conversationId] = [...existing, msg];

    final nextConvs = state.conversations
        .map(
          (c) => c.id == msg.conversationId
              ? c.copyWith(
                  lastMessagePreview: msg.content,
                  lastMessageAt: msg.createdAt,
                  unreadCount: state.selectedConversationId == msg.conversationId
                      ? 0
                      : c.unreadCount + 1,
                )
              : c,
        )
        .toList(growable: false);

    emit(
      state.copyWith(
        conversations: nextConvs,
        messagesByConversation: nextMap,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await _realtime.dispose();
    return super.close();
  }
}
