import 'package:bloc_test/bloc_test.dart';
import 'package:chat_app1/core/errors/app_exception.dart';
import 'package:chat_app1/data/models/message_model.dart';
import 'package:chat_app1/data/repositories/chat_repository.dart';
import 'package:chat_app1/viewmodels/chat/chat_bloc.dart';
import 'package:chat_app1/viewmodels/chat/chat_event.dart';
import 'package:chat_app1/viewmodels/chat/chat_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late MockChatRepository repository;

  final mine = MessageModel(
    id: 'm1',
    senderId: 'a',
    text: 'hello',
    createdAt: DateTime(2024, 1, 1),
  );

  final theirs = MessageModel(
    id: 'm2',
    senderId: 'b',
    text: 'hi there',
    createdAt: DateTime(2024, 1, 1),
  );

  ChatBloc buildBloc() => ChatBloc(
        chatRepository: repository,
        currentUid: 'a',
        otherUid: 'b',
      );

  setUp(() {
    repository = MockChatRepository();
    when(
      () => repository.markAsRead(
        conversationId: any(named: 'conversationId'),
        uid: any(named: 'uid'),
      ),
    ).thenAnswer((_) async {});
  });

  blocTest<ChatBloc, ChatState>(
    'loads messages from the conversation stream',
    setUp: () {
      when(() => repository.streamMessages('a_b'))
          .thenAnswer((_) => Stream.value([mine, theirs]));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const ChatSubscriptionRequested()),
    verify: (bloc) {
      expect(bloc.state.status, ChatStatus.success);
      expect(bloc.state.messages, [mine, theirs]);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'shows an empty conversation',
    setUp: () {
      when(() => repository.streamMessages('a_b'))
          .thenAnswer((_) => Stream.value(const <MessageModel>[]));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const ChatSubscriptionRequested()),
    verify: (bloc) {
      expect(bloc.state.status, ChatStatus.success);
      expect(bloc.state.messages, isEmpty);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'reports a failure when the stream errors',
    setUp: () {
      when(() => repository.streamMessages('a_b')).thenAnswer(
        (_) => Stream<List<MessageModel>>.error(
          const AppException('You do not have permission to do that'),
        ),
      );
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const ChatSubscriptionRequested()),
    verify: (bloc) {
      expect(bloc.state.status, ChatStatus.failure);
      expect(
        bloc.state.errorMessage,
        'You do not have permission to do that',
      );
    },
  );

  blocTest<ChatBloc, ChatState>(
    'marks the conversation as read when the last message is from the other user',
    setUp: () {
      when(() => repository.streamMessages('a_b'))
          .thenAnswer((_) => Stream.value([mine, theirs]));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const ChatSubscriptionRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verify(
        () => repository.markAsRead(conversationId: 'a_b', uid: 'a'),
      ).called(1);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'does not mark as read when the last message is mine',
    setUp: () {
      when(() => repository.streamMessages('a_b'))
          .thenAnswer((_) => Stream.value([theirs, mine]));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const ChatSubscriptionRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verifyNever(
        () => repository.markAsRead(
          conversationId: any(named: 'conversationId'),
          uid: any(named: 'uid'),
        ),
      );
    },
  );

  blocTest<ChatBloc, ChatState>(
    'sends a new message',
    setUp: () {
      when(
        () => repository.sendMessage(
          senderId: any(named: 'senderId'),
          receiverId: any(named: 'receiverId'),
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const MessageSubmitted('hello')),
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verify(
        () => repository.sendMessage(
          senderId: 'a',
          receiverId: 'b',
          text: 'hello',
        ),
      ).called(1);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'reports an error when sending fails',
    setUp: () {
      when(
        () => repository.sendMessage(
          senderId: any(named: 'senderId'),
          receiverId: any(named: 'receiverId'),
          text: any(named: 'text'),
        ),
      ).thenThrow(const AppException('Network error. Check your connection'));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const MessageSubmitted('hello')),
    expect: () => const [
      ChatState(actionError: 'Network error. Check your connection'),
      ChatState(),
    ],
  );

  blocTest<ChatBloc, ChatState>(
    'edits an own message',
    setUp: () {
      when(
        () => repository.updateMessage(
          conversationId: any(named: 'conversationId'),
          messageId: any(named: 'messageId'),
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) {
      bloc.add(MessageEditStarted(mine));
      bloc.add(const MessageSubmitted('hello edited'));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.editingMessage, isNull);
      verify(
        () => repository.updateMessage(
          conversationId: 'a_b',
          messageId: 'm1',
          text: 'hello edited',
        ),
      ).called(1);
      verifyNever(
        () => repository.sendMessage(
          senderId: any(named: 'senderId'),
          receiverId: any(named: 'receiverId'),
          text: any(named: 'text'),
        ),
      );
    },
  );

  blocTest<ChatBloc, ChatState>(
    'does not call update when the text is unchanged',
    build: buildBloc,
    act: (bloc) {
      bloc.add(MessageEditStarted(mine));
      bloc.add(const MessageSubmitted('hello'));
    },
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verifyNever(
        () => repository.updateMessage(
          conversationId: any(named: 'conversationId'),
          messageId: any(named: 'messageId'),
          text: any(named: 'text'),
        ),
      );
    },
  );

  blocTest<ChatBloc, ChatState>(
    'cannot start editing another user message',
    build: buildBloc,
    act: (bloc) => bloc.add(MessageEditStarted(theirs)),
    expect: () => const <ChatState>[],
  );

  blocTest<ChatBloc, ChatState>(
    'cancelling an edit clears the editing message',
    build: buildBloc,
    act: (bloc) {
      bloc.add(MessageEditStarted(mine));
      bloc.add(const MessageEditCancelled());
    },
    verify: (bloc) {
      expect(bloc.state.editingMessage, isNull);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'deletes an own message',
    setUp: () {
      when(
        () => repository.deleteMessage(
          conversationId: any(named: 'conversationId'),
          messageId: any(named: 'messageId'),
        ),
      ).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) => bloc.add(MessageDeleted(mine)),
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verify(
        () => repository.deleteMessage(
          conversationId: 'a_b',
          messageId: 'm1',
        ),
      ).called(1);
    },
  );

  blocTest<ChatBloc, ChatState>(
    'does not delete another user message',
    build: buildBloc,
    act: (bloc) => bloc.add(MessageDeleted(theirs)),
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verifyNever(
        () => repository.deleteMessage(
          conversationId: any(named: 'conversationId'),
          messageId: any(named: 'messageId'),
        ),
      );
    },
  );

  blocTest<ChatBloc, ChatState>(
    'reports an error when deleting fails',
    setUp: () {
      when(
        () => repository.deleteMessage(
          conversationId: any(named: 'conversationId'),
          messageId: any(named: 'messageId'),
        ),
      ).thenThrow(const AppException('You do not have permission to do that'));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(MessageDeleted(mine)),
    expect: () => const [
      ChatState(actionError: 'You do not have permission to do that'),
      ChatState(),
    ],
  );
}
