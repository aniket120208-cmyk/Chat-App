import 'package:equatable/equatable.dart';

import '../../data/models/chat_list_item.dart';

enum UsersStatus { loading, success, failure }

class UsersState extends Equatable {
  final UsersStatus status;
  final List<ChatListItem> items;
  final String? errorMessage;

  const UsersState({
    this.status = UsersStatus.loading,
    this.items = const [],
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, items, errorMessage];
}
