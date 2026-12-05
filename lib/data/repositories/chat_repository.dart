import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/constants/firestore_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static String conversationId(String uidA, String uidB) {
    final ids = [uidA, uidB]..sort();
    return ids.join('_');
  }

  CollectionReference<Map<String, dynamic>> _messages(String conversationId) {
    return _firestore
        .collection(FirestoreConstants.conversations)
        .doc(conversationId)
        .collection(FirestoreConstants.messages);
  }

  Stream<List<MessageModel>> streamMessages(String conversationId) {
    return _messages(conversationId)
        .orderBy(FirestoreConstants.createdAt)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
              .toList(),
        )
        .handleError((Object error) {
      if (error is FirebaseException) throw ErrorMapper.firestore(error);
      throw const AppException('Could not load messages');
    });
  }

  Stream<List<ConversationModel>> streamConversations(String uid) {
    return _firestore
        .collection(FirestoreConstants.conversations)
        .where(FirestoreConstants.participants, arrayContains: uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ConversationModel.fromMap(doc.data(), doc.id))
              .toList(),
        )
        .handleError((Object error) {
      if (error is FirebaseException) throw ErrorMapper.firestore(error);
      throw const AppException('Could not load conversations');
    });
  }

  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw const AppException('Message cannot be empty');
    }

    final id = conversationId(senderId, receiverId);
    final conversationRef =
        _firestore.collection(FirestoreConstants.conversations).doc(id);
    final messageRef =
        conversationRef.collection(FirestoreConstants.messages).doc();

    final batch = _firestore.batch();
    batch.set(
      conversationRef,
      {
        FirestoreConstants.participants: [senderId, receiverId],
        FirestoreConstants.lastMessage: trimmed,
        FirestoreConstants.lastMessageAt: FieldValue.serverTimestamp(),
        FirestoreConstants.lastSenderId: senderId,
        FirestoreConstants.unread: {
          receiverId: FieldValue.increment(1),
        },
      },
      SetOptions(merge: true),
    );
    batch.set(messageRef, {
      FirestoreConstants.senderId: senderId,
      FirestoreConstants.text: trimmed,
      FirestoreConstants.createdAt: FieldValue.serverTimestamp(),
      FirestoreConstants.isEdited: false,
    });

    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      throw ErrorMapper.firestore(e);
    }
  }

  Future<void> updateMessage({
    required String conversationId,
    required String messageId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw const AppException('Message cannot be empty');
    }

    try {
      await _messages(conversationId).doc(messageId).update({
        FirestoreConstants.text: trimmed,
        FirestoreConstants.updatedAt: FieldValue.serverTimestamp(),
        FirestoreConstants.isEdited: true,
      });
    } on FirebaseException catch (e) {
      throw ErrorMapper.firestore(e);
    }
  }

  Future<void> deleteMessage({
    required String conversationId,
    required String messageId,
  }) async {
    try {
      await _messages(conversationId).doc(messageId).delete();
    } on FirebaseException catch (e) {
      throw ErrorMapper.firestore(e);
    }
  }

  Future<void> markAsRead({
    required String conversationId,
    required String uid,
  }) async {
    try {
      await _firestore
          .collection(FirestoreConstants.conversations)
          .doc(conversationId)
          .update({'${FirestoreConstants.unread}.$uid': 0});
    } on FirebaseException catch (e) {
      throw ErrorMapper.firestore(e);
    }
  }
}