import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/app_snackbar.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_event.dart';
import '../../viewmodels/auth/auth_state.dart';
import '../../viewmodels/users/users_bloc.dart';
import '../../viewmodels/users/users_event.dart';
import '../../viewmodels/users/users_state.dart';
import '../chat/chat_screen.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import 'chat_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const SignOutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = context.read<AuthBloc>().state.user?.uid ?? '';

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) =>
          AppSnackBar.error(context, state.errorMessage!),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chats'),
          actions: [
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () => _confirmSignOut(context),
            ),
          ],
        ),
        body: BlocBuilder<UsersBloc, UsersState>(
          builder: (context, state) {
            switch (state.status) {
              case UsersStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case UsersStatus.failure:
                return ErrorView(
                  message: state.errorMessage ?? 'Could not load chats',
                  onRetry: () => context
                      .read<UsersBloc>()
                      .add(const UsersSubscriptionRequested()),
                );
              case UsersStatus.success:
                if (state.items.isEmpty) {
                  return const EmptyView(
                    icon: Icons.people_outline,
                    title: 'No other users yet',
                    subtitle:
                        'Create another account to start a conversation',
                  );
                }
                return ListView.separated(
                  itemCount: state.items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 76),
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return ChatTile(
                      key: ValueKey(item.user.uid),
                      item: item,
                      currentUid: currentUid,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(otherUser: item.user),
                        ),
                      ),
                    );
                  },
                );
            }
          },
        ),
      ),
    );
  }
}
