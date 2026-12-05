import 'package:bloc_test/bloc_test.dart';
import 'package:chat_app1/core/errors/app_exception.dart';
import 'package:chat_app1/data/models/user_model.dart';
import 'package:chat_app1/data/repositories/user_repository.dart';
import 'package:chat_app1/viewmodels/users/users_bloc.dart';
import 'package:chat_app1/viewmodels/users/users_event.dart';
import 'package:chat_app1/viewmodels/users/users_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late MockUserRepository repository;

  const user = UserModel(
    uid: 'b',
    name: 'Ben',
    email: 'ben@example.com',
    mobile: '9876543210',
  );

  setUp(() {
    repository = MockUserRepository();
  });

  blocTest<UsersBloc, UsersState>(
    'loads other users',
    setUp: () {
      when(() => repository.streamOtherUsers('a'))
          .thenAnswer((_) => Stream.value([user]));
    },
    build: () => UsersBloc(userRepository: repository, currentUid: 'a'),
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    verify: (bloc) {
      expect(bloc.state.status, UsersStatus.success);
      expect(bloc.state.users, [user]);
    },
  );

  blocTest<UsersBloc, UsersState>(
    'returns an empty list when nobody else is registered',
    setUp: () {
      when(() => repository.streamOtherUsers('a'))
          .thenAnswer((_) => Stream.value(const <UserModel>[]));
    },
    build: () => UsersBloc(userRepository: repository, currentUid: 'a'),
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    verify: (bloc) {
      expect(bloc.state.status, UsersStatus.success);
      expect(bloc.state.users, isEmpty);
    },
  );

  blocTest<UsersBloc, UsersState>(
    'reports a failure when the stream errors',
    setUp: () {
      when(() => repository.streamOtherUsers('a')).thenAnswer(
        (_) => Stream<List<UserModel>>.error(
          const AppException('Network error. Check your connection'),
        ),
      );
    },
    build: () => UsersBloc(userRepository: repository, currentUid: 'a'),
    act: (bloc) => bloc.add(const UsersSubscriptionRequested()),
    verify: (bloc) {
      expect(bloc.state.status, UsersStatus.failure);
      expect(bloc.state.errorMessage, 'Network error. Check your connection');
    },
  );
}