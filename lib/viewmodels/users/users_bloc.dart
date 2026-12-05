import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../core/errors/app_exception.dart';
import '../../data/models/chat_list_item.dart';
import '../../data/models/conversation_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'users_event.dart';
import 'users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final UserRepository _userRepository;
  final ChatRepository _chatRepository;
  final String _currentUid;

  UsersBloc({
    required UserRepository userRepository,
    required ChatRepository chatRepository,
    required String currentUid,
  })  : _userRepository = userRepository,
        _chatRepository = chatRepository,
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

    final stream = Rx.combineLatest2<List<UserModel>, List<ConversationModel>,
        List<ChatListItem>>(
      _userRepository.streamOtherUsers(_currentUid),
      _chatRepository.streamConversations(_currentUid),
      _buildItems,
    );

    await emit.forEach<List<ChatListItem>>(
      stream,
      onData: (items) => UsersState(
        status: UsersStatus.success,
        items: items,
      ),
      onError: (error, _) => UsersState(
        status: UsersStatus.failure,
        errorMessage:
            error is AppException ? error.message : 'Could not load chats',
      ),
    );
  }

  List<ChatListItem> _buildItems(
    List<UserModel> users,
    List<ConversationModel> conversations,
  ) {
    final byId = {for (final c in conversations) c.id: c};
    final now = DateTime.now();

    final items = users
        .map(
          (user) => ChatListItem(
            user: user,
            conversation:
                byId[ChatRepository.conversationId(_currentUid, user.uid)],
          ),
        )
        .toList();

    items.sort((a, b) {
      final aConversation = a.conversation;
      final bConversation = b.conversation;

      if (aConversation != null && bConversation != null) {
        final aTime = aConversation.lastMessageAt ?? now;
        final bTime = bConversation.lastMessageAt ?? now;
        final byTime = bTime.compareTo(aTime);
        if (byTime != 0) return byTime;
      } else if (aConversation != null) {
        return -1;
      } else if (bConversation != null) {
        return 1;
      }

      return a.user.name.toLowerCase().compareTo(b.user.name.toLowerCase());
    });

    return items;
  }
}
