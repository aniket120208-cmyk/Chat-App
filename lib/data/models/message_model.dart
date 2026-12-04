import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../core/constants/firestore_constants.dart';

class MessageModel extends Equatable {
  final String id;
  final String senderId;
  final String text;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isEdited;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
    this.updatedAt,
    this.isEdited = false,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    final created = map[FirestoreConstants.createdAt];
    final updated = map[FirestoreConstants.updatedAt];
    return MessageModel(
      id: id,
      senderId: (map[FirestoreConstants.senderId] ?? '') as String,
      text: (map[FirestoreConstants.text] ?? '') as String,
      createdAt: created is Timestamp ? created.toDate() : null,
      updatedAt: updated is Timestamp ? updated.toDate() : null,
      isEdited: (map[FirestoreConstants.isEdited] ?? false) as bool,
    );
  }

  bool isMine(String uid) => senderId == uid;

  @override
  List<Object?> get props =>
      [id, senderId, text, createdAt, updatedAt, isEdited];
}