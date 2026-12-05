import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/constants/firestore_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/utils/mobile_utils.dart';
import '../models/user_model.dart';

class AuthRepository {
  static const String _mobileTakenMessage =
      'This mobile number is already registered';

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
    final mobileKey = MobileUtils.key(mobile);
    await _ensureMobileAvailable(mobileKey);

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

    final batch = _firestore.batch();
    batch.set(
      _firestore.collection(FirestoreConstants.users).doc(user.uid),
      profile.toMap(),
    );
    batch.set(
      _firestore.collection(FirestoreConstants.mobiles).doc(mobileKey),
      {
        FirestoreConstants.uid: user.uid,
        FirestoreConstants.mobile: profile.mobile,
      },
    );

    try {
      await user.updateDisplayName(profile.name);
      await batch.commit();
    } on FirebaseException catch (e) {
      final taken = await _isMobileTakenByAnother(mobileKey, user.uid);
      try {
        await user.delete();
      } catch (_) {}
      if (taken) throw const AppException(_mobileTakenMessage);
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

  Future<void> _ensureMobileAvailable(String mobileKey) async {
    try {
      final doc = await _firestore
          .collection(FirestoreConstants.mobiles)
          .doc(mobileKey)
          .get();
      if (doc.exists) throw const AppException(_mobileTakenMessage);
    } on FirebaseException catch (e) {
      throw ErrorMapper.firestore(e);
    }
  }

  Future<bool> _isMobileTakenByAnother(String mobileKey, String uid) async {
    try {
      final doc = await _firestore
          .collection(FirestoreConstants.mobiles)
          .doc(mobileKey)
          .get();
      return doc.exists && doc.data()?[FirestoreConstants.uid] != uid;
    } catch (_) {
      return false;
    }
  }
}