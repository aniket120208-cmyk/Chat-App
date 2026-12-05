import 'package:equatable/equatable.dart';
import '../../data/models/message_model.dart';

enum ChatStatus { loading, success, failure }

class ChatState extends Equatable {
  final ChatStatus status;
  final List<MessageModel> messages;
  final MessageModel? editingMessage;
  final String? errorMessage;
  final String? actionError;

  const ChatState({
    this.status = ChatStatus.loading,
    this.messages = const [],
    this.editingMessage,
    this.errorMessage,
    this.actionError,
  });

  ChatState copyWith({
    ChatStatus? status,
    List<MessageModel>? messages,
    MessageModel? editingMessage,
    bool clearEditing = false,
    String? errorMessage,
    String? actionError,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      editingMessage:
          clearEditing ? null : (editingMessage ?? this.editingMessage),
      errorMessage: errorMessage ?? this.errorMessage,
      actionError: actionError,
    );
  }

  @override
  List<Object?> get props => [status, messages, editingMessage, errorMessage, actionError];
}