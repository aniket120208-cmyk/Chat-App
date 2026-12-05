import 'package:equatable/equatable.dart';

import '../../data/models/user_model.dart';

enum UsersStatus { loading, success, failure }

class UsersState extends Equatable {
  final UsersStatus status;
  final List<UserModel> users;
  final String? errorMessage;

  const UsersState({
    this.status = UsersStatus.loading,
    this.users = const [],
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, users, errorMessage];
}