import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import '../../core/constants/firestore_constants.dart';

class UserModel extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String mobile;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.mobile,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final created = map[FirestoreConstants.createdAt];
    return UserModel(
      uid: id,
      name: (map[FirestoreConstants.name] ?? '') as String,
      email: (map[FirestoreConstants.email] ?? '') as String,
      mobile: (map[FirestoreConstants.mobile] ?? '') as String,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      FirestoreConstants.uid: uid,
      FirestoreConstants.name: name,
      FirestoreConstants.email: email,
      FirestoreConstants.mobile: mobile,
      FirestoreConstants.createdAt: FieldValue.serverTimestamp(),
    };
  }

  @override
  List<Object?> get props => [uid, name, email, mobile, createdAt];
}