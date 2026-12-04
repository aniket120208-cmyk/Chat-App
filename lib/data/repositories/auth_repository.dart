import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/constants/firestore_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserModel> signUp({
    required String name,
    required String mobile,
    required String email,
    required String password,
  }) async {
    UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw ErrorMapper.auth(e);
    }

    final user = credential.user;
    if (user == null) {
      throw const AppException('Could not create the account');
    }

    final profile = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      mobile: mobile.trim(),
    );

    try {
      await user.updateDisplayName(profile.name);
      await _firestore
          .collection(FirestoreConstants.users)
          .doc(user.uid)
          .set(profile.toMap());
    } on FirebaseException catch (e) {
      try {
        await user.delete();
      } catch (_) {}
      throw ErrorMapper.firestore(e);
    }

    return profile;
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw ErrorMapper.auth(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw ErrorMapper.auth(e);
    }
  }
}