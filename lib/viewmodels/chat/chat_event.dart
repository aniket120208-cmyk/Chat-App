import 'package:equatable/equatable.dart';
import '../../data/models/message_model.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatSubscriptionRequested extends ChatEvent {
  const ChatSubscriptionRequested();
}

class MessageSubmitted extends ChatEvent {
  final String text;

  const MessageSubmitted(this.text);

  @override
  List<Object?> get props => [text];
}

class MessageEditStarted extends ChatEvent {
  final MessageModel message;

  const MessageEditStarted(this.message);

  @override
  List<Object?> get props => [message];
}

class MessageEditCancelled extends ChatEvent {
  const MessageEditCancelled();
}

class MessageDeleted extends ChatEvent {
  final MessageModel message;

  const MessageDeleted(this.message);

  @override
  List<Object?> get props => [message];
}