import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/app_snackbar.dart';
import '../../data/models/message_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/chat_repository.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_state.dart';
import '../../viewmodels/chat/chat_bloc.dart';
import '../../viewmodels/chat/chat_event.dart';
import '../../viewmodels/chat/chat_state.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/user_avatar.dart';
import 'message_input.dart';
import 'message_list.dart';

enum _MessageAction { edit, delete }

class ChatScreen extends StatelessWidget {
  final UserModel otherUser;

  const ChatScreen({super.key, required this.otherUser});

  @override
  Widget build(BuildContext context) {
    final currentUid = context.read<AuthBloc>().state.user!.uid;

    return BlocProvider(
      create: (context) => ChatBloc(
        chatRepository: context.read<ChatRepository>(),
        currentUid: currentUid,
        otherUid: otherUser.uid,
      )..add(const ChatSubscriptionRequested()),
      child: _ChatView(otherUser: otherUser, currentUid: currentUid),
    );
  }
}

class _ChatView extends StatefulWidget {
  final UserModel otherUser;
  final String currentUid;

  const _ChatView({required this.otherUser, required this.currentUid});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    context.read<ChatBloc>().add(MessageSubmitted(text));
    _controller.clear();
  }

  void _onEditingChanged(BuildContext context, ChatState state) {
    final editing = state.editingMessage;
    if (editing == null) {
      _controller.clear();
      return;
    }
    _controller.value = TextEditingValue(
      text: editing.text,
      selection: TextSelection.collapsed(offset: editing.text.length),
    );
    _focusNode.requestFocus();
  }

  Future<void> _showActions(MessageModel message) async {
    final action = await showModalBottomSheet<_MessageAction>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () => Navigator.of(sheetContext).pop(_MessageAction.edit),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_MessageAction.delete),
            ),
          ],
        ),
      ),
    );

    if (!mounted || action == null) return;

    switch (action) {
      case _MessageAction.edit:
        context.read<ChatBloc>().add(MessageEditStarted(message));
      case _MessageAction.delete:
        await _confirmDelete(message);
    }
  }

  Future<void> _confirmDelete(MessageModel message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete message'),
        content: const Text('This message will be removed for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<ChatBloc>().add(MessageDeleted(message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (previous, current) =>
              previous.actionError != current.actionError &&
              current.actionError != null,
          listener: (context, state) =>
              AppSnackBar.error(context, state.actionError!),
        ),
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (previous, current) =>
              previous.editingMessage?.id != current.editingMessage?.id,
          listener: _onEditingChanged,
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.status != AuthStatus.unauthenticated &&
              current.status == AuthStatus.unauthenticated,
          listener: (context, state) =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(
            children: [
              UserAvatar(name: widget.otherUser.name, radius: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.otherUser.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      widget.otherUser.mobile,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                buildWhen: (previous, current) =>
                    previous.status != current.status ||
                    previous.messages != current.messages ||
                    previous.errorMessage != current.errorMessage,
                builder: (context, state) {
                  switch (state.status) {
                    case ChatStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case ChatStatus.failure:
                      return ErrorView(
                        message: state.errorMessage ?? 'Could not load messages',
                        onRetry: () => context
                            .read<ChatBloc>()
                            .add(const ChatSubscriptionRequested()),
                      );
                    case ChatStatus.success:
                      if (state.messages.isEmpty) {
                        return EmptyView(
                          icon: Icons.chat_bubble_outline,
                          title: 'No messages yet',
                          subtitle: 'Say hello to ${widget.otherUser.name}',
                        );
                      }
                      return MessageList(
                        messages: state.messages,
                        currentUid: widget.currentUid,
                        onMessageActions: _showActions,
                      );
                  }
                },
              ),
            ),
            BlocBuilder<ChatBloc, ChatState>(
              buildWhen: (previous, current) =>
                  previous.editingMessage != current.editingMessage,
              builder: (context, state) {
                return MessageInput(
                  controller: _controller,
                  focusNode: _focusNode,
                  isEditing: state.editingMessage != null,
                  onSubmit: _submit,
                  onCancelEdit: () => context
                      .read<ChatBloc>()
                      .add(const MessageEditCancelled()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}