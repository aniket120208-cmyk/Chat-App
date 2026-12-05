import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/errors/app_exception.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepository;
  final String _currentUid;
  final String _otherUid;
  final String _conversationId;
  String? _lastMarkedId;

  ChatBloc({
    required ChatRepository chatRepository,
    required String currentUid,
    required String otherUid,
  })  : _chatRepository = chatRepository,
        _currentUid = currentUid,
        _otherUid = otherUid,
        _conversationId = ChatRepository.conversationId(currentUid, otherUid),
        super(const ChatState()) {
    on<ChatSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<MessageSubmitted>(_onMessageSubmitted, transformer: concurrent());
    on<MessageDeleted>(_onMessageDeleted, transformer: concurrent());
    on<MessageEditStarted>(_onEditStarted);
    on<MessageEditCancelled>(_onEditCancelled);
  }

  Future<void> _onSubscriptionRequested(
    ChatSubscriptionRequested event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(status: ChatStatus.loading));
    await emit.forEach<List<MessageModel>>(
      _chatRepository.streamMessages(_conversationId),
      onData: (messages) {
        _markReadIfNeeded(messages);
        final editing = state.editingMessage;
        final stillExists =
            editing != null && messages.any((m) => m.id == editing.id);
        return state.copyWith(
          status: ChatStatus.success,
          messages: messages,
          clearEditing: !stillExists,
        );
      },
      onError: (error, _) => state.copyWith(
        status: ChatStatus.failure,
        errorMessage:
            error is AppException ? error.message : 'Could not load messages',
      ),
    );
  }

  Future<void> _onMessageSubmitted(
    MessageSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    final editing = state.editingMessage;
    try {
      if (editing == null) {
        await _chatRepository.sendMessage(
          senderId: _currentUid,
          receiverId: _otherUid,
          text: event.text,
        );
      } else {
        emit(state.copyWith(clearEditing: true));
        if (event.text.trim() == editing.text) return;
        await _chatRepository.updateMessage(
          conversationId: _conversationId,
          messageId: editing.id,
          text: event.text,
        );
      }
    } on AppException catch (e) {
      _reportError(emit, e.message);
    } catch (_) {
      _reportError(
        emit,
        editing == null
            ? 'Could not send the message'
            : 'Could not update the message',
      );
    }
  }

  Future<void> _onMessageDeleted(
    MessageDeleted event,
    Emitter<ChatState> emit,
  ) async {
    if (!event.message.isMine(_currentUid)) return;
    try {
      await _chatRepository.deleteMessage(
        conversationId: _conversationId,
        messageId: event.message.id,
      );
    } on AppException catch (e) {
      _reportError(emit, e.message);
    } catch (_) {
      _reportError(emit, 'Could not delete the message');
    }
  }

  void _onEditStarted(MessageEditStarted event, Emitter<ChatState> emit) {
    if (!event.message.isMine(_currentUid)) return;
    emit(state.copyWith(editingMessage: event.message));
  }

  void _onEditCancelled(MessageEditCancelled event, Emitter<ChatState> emit) {
    emit(state.copyWith(clearEditing: true));
  }

  void _markReadIfNeeded(List<MessageModel> messages) {
    if (messages.isEmpty) return;
    final last = messages.last;
    if (last.isMine(_currentUid) || last.id == _lastMarkedId) return;
    _lastMarkedId = last.id;
    _chatRepository
        .markAsRead(conversationId: _conversationId, uid: _currentUid)
        .catchError((_) {});
  }

  void _reportError(Emitter<ChatState> emit, String message) {
    emit(state.copyWith(actionError: message));
    emit(state.copyWith());
  }
}