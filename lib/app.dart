import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'viewmodels/auth/auth_bloc.dart';
import 'viewmodels/auth/auth_event.dart';
import 'viewmodels/auth/auth_state.dart';
import 'views/auth/login_screen.dart';

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AuthRepository(),
      child: BlocProvider(
        create: (context) => AuthBloc(
          authRepository: context.read<AuthRepository>(),
        )..add(const AuthSubscriptionRequested()),
        child: MaterialApp(
          title: 'Flutter Chat',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const _TemporaryHome(),
        ),
      ),
    );
  }
}

class _TemporaryHome extends StatelessWidget {
  const _TemporaryHome();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.unauthenticated:
            return const LoginScreen();
          case AuthStatus.authenticated:
            return Scaffold(
              appBar: AppBar(
                title: const Text('Signed in'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () => context
                        .read<AuthBloc>()
                        .add(const SignOutRequested()),
                  ),
                ],
              ),
              body: Center(child: Text(state.user?.email ?? '')),
            );
        }
      },
    );
  }
}