import 'package:equatable/equatable.dart';
import 'conversation_model.dart';
import 'user_model.dart';

class ChatListItem extends Equatable {
  final UserModel user;
  final ConversationModel? conversation;

  const ChatListItem({required this.user, this.conversation});

  bool get hasConversation => conversation != null;

  int unreadFor(String uid) => conversation?.unreadFor(uid) ?? 0;

  @override
  List<Object?> get props => [user, conversation];
}