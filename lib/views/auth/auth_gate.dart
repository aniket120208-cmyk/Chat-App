import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../viewmodels/auth/auth_bloc.dart';
import '../../viewmodels/auth/auth_state.dart';
import '../../viewmodels/users/users_bloc.dart';
import '../../viewmodels/users/users_event.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.user?.uid != current.user?.uid,
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.unauthenticated:
            return const LoginScreen();
          case AuthStatus.authenticated:
            final uid = state.user!.uid;
            return BlocProvider(
              key: ValueKey(uid),
              create: (context) => UsersBloc(
                userRepository: context.read<UserRepository>(),
                chatRepository: context.read<ChatRepository>(),
                currentUid: uid,
              )..add(const UsersSubscriptionRequested()),
              child: const HomeScreen(),
            );
        }
      },
    );
  }
}
