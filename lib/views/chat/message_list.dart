import 'package:flutter/material.dart';
import '../../data/models/message_model.dart';
import 'message_bubble.dart';

class MessageList extends StatelessWidget {
  final List<MessageModel> messages;
  final String currentUid;
  final ValueChanged<MessageModel> onMessageActions;

  const MessageList({
    super.key,
    required this.messages,
    required this.currentUid,
    required this.onMessageActions,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        final isMine = message.isMine(currentUid);
        final canAct = isMine && message.createdAt != null;
        return MessageBubble(
          key: ValueKey(message.id),
          message: message,
          isMine: isMine,
          onActions: canAct ? () => onMessageActions(message) : null,
        );
      },
    );
  }
}