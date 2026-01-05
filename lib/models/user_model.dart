import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final DateTime? createdAt;
  final List<String>? favorites; // Danh sách thành phố yêu thích

  UserModel({
    required this.uid,
    required this.email,
    this.createdAt,
    this.favorites,
  });

  // Chuyển dữ liệu từ Firestore (Map) sang đối tượng UserModel
  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      favorites: List<String>.from(data['favorites'] ?? []),
    );
  }

  // Chuyển đối tượng UserModel sang Map để lưu lên Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'favorites': favorites ?? [],
    };
  }
}
