import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/constants/firestore_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<UserModel>> streamOtherUsers(String currentUid) {
    return _firestore
        .collection(FirestoreConstants.users)
        .snapshots()
        .map((snapshot) {
      final users = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .where((user) => user.uid != currentUid)
          .toList();
      users.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return users;
    }).handleError((Object error) {
      if (error is FirebaseException) throw ErrorMapper.firestore(error);
      throw const AppException('Could not load users');
    });
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirestoreConstants.users)
          .doc(uid)
          .get();
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return UserModel.fromMap(data, doc.id);
    } on FirebaseException catch (e) {
      throw ErrorMapper.firestore(e);
    }
  }
}