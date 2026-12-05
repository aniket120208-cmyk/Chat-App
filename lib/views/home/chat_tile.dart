import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/chat_list_item.dart';
import '../widgets/unread_badge.dart';
import '../widgets/user_avatar.dart';

class ChatTile extends StatelessWidget {
  final ChatListItem item;
  final String currentUid;
  final VoidCallback onTap;

  const ChatTile({
    super.key,
    required this.item,
    required this.currentUid,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final conversation = item.conversation;
    final unread = item.unreadFor(currentUid);
    final hasUnread = unread > 0;
    final lastAt = conversation?.lastMessageAt;

    final String preview;
    if (conversation == null) {
      preview = item.user.mobile;
    } else if (conversation.lastSenderId == currentUid) {
      preview = 'You: ${conversation.lastMessage}';
    } else {
      preview = conversation.lastMessage;
    }

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: UserAvatar(name: item.user.name),
      title: Text(
        item.user.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        preview,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: hasUnread
            ? TextStyle(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              )
            : null,
      ),
      trailing: conversation == null
          ? const Icon(Icons.chevron_right)
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (lastAt != null)
                  Text(
                    DateFormatter.chatTime(lastAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: hasUnread ? scheme.primary : scheme.outline,
                      fontWeight:
                          hasUnread ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                if (hasUnread) ...[
                  const SizedBox(height: 4),
                  UnreadBadge(count: unread),
                ],
              ],
            ),
    );
  }
}
