import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../core/constants/firestore_constants.dart';

class ConversationModel extends Equatable {
  final String id;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final String lastSenderId;
  final Map<String, int> unread;

  const ConversationModel({
    required this.id,
    required this.lastMessage,
    this.lastMessageAt,
    this.lastSenderId = '',
    this.unread = const {},
  });

  factory ConversationModel.fromMap(Map<String, dynamic> map, String id) {
    final timestamp = map[FirestoreConstants.lastMessageAt];
    final rawUnread = map[FirestoreConstants.unread];
    final counts = <String, int>{};
    if (rawUnread is Map) {
      rawUnread.forEach((key, value) {
        if (value is num) counts[key.toString()] = value.toInt();
      });
    }
    return ConversationModel(
      id: id,
      lastMessage: (map[FirestoreConstants.lastMessage] ?? '') as String,
      lastMessageAt: timestamp is Timestamp ? timestamp.toDate() : null,
      lastSenderId: (map[FirestoreConstants.lastSenderId] ?? '') as String,
      unread: counts,
    );
  }

  int unreadFor(String uid) => unread[uid] ?? 0;

  @override
  List<Object?> get props =>
      [id, lastMessage, lastMessageAt, lastSenderId, unread];
}