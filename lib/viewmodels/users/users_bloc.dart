import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/errors/app_exception.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import 'users_event.dart';
import 'users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final UserRepository _userRepository;
  final String _currentUid;

  UsersBloc({
    required UserRepository userRepository,
    required String currentUid,
  })  : _userRepository = userRepository,
        _currentUid = currentUid,
        super(const UsersState()) {
    on<UsersSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
  }

  Future<void> _onSubscriptionRequested(
    UsersSubscriptionRequested event,
    Emitter<UsersState> emit,
  ) async {
    emit(const UsersState(status: UsersStatus.loading));
    await emit.forEach<List<UserModel>>(
      _userRepository.streamOtherUsers(_currentUid),
      onData: (users) => UsersState(
        status: UsersStatus.success,
        users: users,
      ),
      onError: (error, _) => UsersState(
        status: UsersStatus.failure,
        errorMessage:
            error is AppException ? error.message : 'Could not load users',
      ),
    );
  }
}