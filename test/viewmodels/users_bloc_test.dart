import 'package:bloc_test/bloc_test.dart';
import 'package:chat_app1/core/errors/app_exception.dart';
import 'package:chat_app1/data/models/conversation_model.dart';
import 'package:chat_app1/data/models/user_model.dart';
import 'package:chat_app1/data/repositories/chat_repository.dart';
import 'package:chat_app1/data/repositories/user_repository.dart';
import 'package:chat_app1/viewmodels/users/users_bloc.dart';
import 'package:chat_app1/viewmodels/users/users_event.dart';
import 'package:chat_app1/viewmodels/users/users_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

class MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late MockUserRepository userRepository;
  late MockChatRepository chatRepository;

  const ben = UserModel(
    uid: 'b',
    name: 'Ben',
    email: 'ben@example.com',
    mobile: '9876543210',
  );

  const cara = UserModel(
    uid: 'c',
    name: 'Cara',
    email: 'cara@example.com',
    mobile: '9876543211',
  );

  UsersBloc buildBloc() => UsersBloc(
        userRepository: userRepository,
        chatRepository: chatRepository,
        currentUid: 'a',
      );

  setUp(() {
    userRepository = MockUserRepository();
    chatRepository = MockChatRepository();
  });

  blocTest<UsersBloc, UsersState>(
    'lists users alphabetically when there are no conversations',
    setUp: () {
      when(() => userRepository.streamOtherUsers('a'))
          .thenAnswer((_) => Stream.value([ben, cara]));
      when(() => chatRepository.streamConversations('a'))
          .thenAnswer((_) => Stream.value(const <ConversationModel>[]));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.status, UsersStatus.success);
      expect(bloc.state.items.map((i) => i.user.name), ['Ben', 'Cara']);
      expect(bloc.state.items.every((i) => !i.hasConversation), isTrue);
    },
  );

  blocTest<UsersBloc, UsersState>(
    'puts the most recent conversation first',
    setUp: () {
      when(() => userRepository.streamOtherUsers('a'))
          .thenAnswer((_) => Stream.value([ben, cara]));
      when(() => chatRepository.streamConversations('a')).thenAnswer(
        (_) => Stream.value([
          ConversationModel(
            id: 'a_b',
            lastMessage: 'older',
            lastMessageAt: DateTime(2024, 1, 1),
          ),
          ConversationModel(
            id: 'a_c',
            lastMessage: 'newer',
            lastMessageAt: DateTime(2024, 1, 2),
          ),
        ]),
      );
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.items.map((i) => i.user.name), ['Cara', 'Ben']);
    },
  );

  blocTest<UsersBloc, UsersState>(
    'ranks users with conversations above users without',
    setUp: () {
      when(() => userRepository.streamOtherUsers('a'))
          .thenAnswer((_) => Stream.value([ben, cara]));
      when(() => chatRepository.streamConversations('a')).thenAnswer(
        (_) => Stream.value([
          ConversationModel(
            id: 'a_c',
            lastMessage: 'hi',
            lastMessageAt: DateTime(2024, 1, 1),
          ),
        ]),
      );
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.items.first.user.name, 'Cara');
      expect(bloc.state.items.last.hasConversation, isFalse);
    },
  );

  blocTest<UsersBloc, UsersState>(
    'exposes the unread count for the current user only',
    setUp: () {
      when(() => userRepository.streamOtherUsers('a'))
          .thenAnswer((_) => Stream.value([ben]));
      when(() => chatRepository.streamConversations('a')).thenAnswer(
        (_) => Stream.value([
          ConversationModel(
            id: 'a_b',
            lastMessage: 'hello',
            lastMessageAt: DateTime(2024, 1, 1),
            lastSenderId: 'b',
            unread: const {'a': 3, 'b': 1},
          ),
        ]),
      );
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.items.single.unreadFor('a'), 3);
    },
  );

  blocTest<UsersBloc, UsersState>(
    'reports a failure when the users stream errors',
    setUp: () {
      when(() => userRepository.streamOtherUsers('a')).thenAnswer(
        (_) => Stream<List<UserModel>>.error(
          const AppException('Network error. Check your connection'),
        ),
      );
      when(() => chatRepository.streamConversations('a'))
          .thenAnswer((_) => Stream.value(const <ConversationModel>[]));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.status, UsersStatus.failure);
      expect(bloc.state.errorMessage, 'Network error. Check your connection');
    },
  );
}
