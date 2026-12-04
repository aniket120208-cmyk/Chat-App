import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app_exception.dart';

class ErrorMapper {
  ErrorMapper._();

  static AppException auth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return const AppException('The email address is not valid');
      case 'user-disabled':
        return const AppException('This account has been disabled');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AppException('Incorrect email or password');
      case 'email-already-in-use':
        return const AppException('An account already exists for this email');
      case 'weak-password':
        return const AppException('The password is too weak');
      case 'too-many-requests':
        return const AppException('Too many attempts. Try again later');
      case 'network-request-failed':
        return const AppException('No internet connection');
      case 'operation-not-allowed':
        return const AppException('Email sign-in is not enabled');
      default:
        return const AppException('Authentication failed. Please try again');
    }
  }

  static AppException firestore(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const AppException('You do not have permission to do that');
      case 'unavailable':
      case 'deadline-exceeded':
        return const AppException('Network error. Check your connection');
      case 'not-found':
        return const AppException('The requested data was not found');
      default:
        return const AppException('Something went wrong. Please try again');
    }
  }
}