import 'package:chat_app1/data/models/message_model.dart';
import 'package:chat_app1/data/repositories/chat_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MessageModel', () {
    test('fromMap reads all fields', () {
      final message = MessageModel.fromMap({
        'senderId': 'a',
        'text': 'hello',
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'isEdited': true,
      }, 'm1');

      expect(message.id, 'm1');
      expect(message.senderId, 'a');
      expect(message.text, 'hello');
      expect(message.createdAt, DateTime(2024, 1, 1));
      expect(message.isEdited, isTrue);
    });

    test('fromMap handles a pending server timestamp', () {
      final message = MessageModel.fromMap({
        'senderId': 'a',
        'text': 'hello',
        'createdAt': null,
      }, 'm1');

      expect(message.createdAt, isNull);
      expect(message.isEdited, isFalse);
    });

    test('isMine compares the sender with the current uid', () {
      const message = MessageModel(id: 'm1', senderId: 'a', text: 'hi');

      expect(message.isMine('a'), isTrue);
      expect(message.isMine('b'), isFalse);
    });
  });

  group('ChatRepository.conversationId', () {
    test('is identical regardless of argument order', () {
      expect(ChatRepository.conversationId('b', 'a'), 'a_b');
      expect(ChatRepository.conversationId('a', 'b'), 'a_b');
    });
  });
}