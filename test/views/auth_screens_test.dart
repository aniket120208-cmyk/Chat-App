import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chat_app1/core/theme/app_theme.dart';
import 'package:chat_app1/viewmodels/auth/auth_bloc.dart';
import 'package:chat_app1/viewmodels/auth/auth_event.dart';
import 'package:chat_app1/viewmodels/auth/auth_state.dart';
import 'package:chat_app1/views/auth/login_screen.dart';
import 'package:chat_app1/views/auth/sign_up_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockAuthBloc bloc;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    bloc = MockAuthBloc();
    whenListen(
      bloc,
      const Stream<AuthState>.empty(),
      initialState: const AuthState(status: AuthStatus.unauthenticated),
    );
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<AuthBloc>.value(value: bloc, child: screen),
      ),
    );
  }

  group('LoginScreen', () {
    testWidgets('shows validation errors and sends nothing for empty input',
        (tester) async {
      await pumpScreen(tester, const LoginScreen());

      await tester.tap(find.text('Sign In'));
      await tester.pump();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('rejects a malformed email', (tester) async {
      await pumpScreen(tester, const LoginScreen());

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'not-an-email',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'abc12345');
      await tester.tap(find.text('Sign In'));
      await tester.pump();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('dispatches SignInRequested for valid input', (tester) async {
      await pumpScreen(tester, const LoginScreen());

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'asha@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'abc12345');
      await tester.tap(find.text('Sign In'));
      await tester.pump();

      verify(
        () => bloc.add(
          const SignInRequested(
            email: 'asha@example.com',
            password: 'abc12345',
          ),
        ),
      ).called(1);
    });
  });

  group('SignUpScreen', () {
    testWidgets('shows validation errors for empty input', (tester) async {
      await pumpScreen(tester, const SignUpScreen());

      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Mobile number is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('rejects mismatched passwords', (tester) async {
      await pumpScreen(tester, const SignUpScreen());

      await tester.enterText(find.byType(TextFormField).at(0), 'Asha');
      await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'asha@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(3), 'abc12345');
      await tester.enterText(find.byType(TextFormField).at(4), 'abc12399');
      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('dispatches SignUpRequested for valid input', (tester) async {
      await pumpScreen(tester, const SignUpScreen());

      await tester.enterText(find.byType(TextFormField).at(0), 'Asha');
      await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'asha@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(3), 'abc12345');
      await tester.enterText(find.byType(TextFormField).at(4), 'abc12345');
      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      verify(
        () => bloc.add(
          const SignUpRequested(
            name: 'Asha',
            mobile: '9876543210',
            email: 'asha@example.com',
            password: 'abc12345',
          ),
        ),
      ).called(1);
    });
  });
}