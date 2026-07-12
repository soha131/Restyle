import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user.dart';

class UserModel extends AuthUser {
  const UserModel({
    required super.uid,
    required super.email,
    super.fullName,
    super.phone,
    super.city,
    super.profileImageUrl,
    super.isEmailVerified,
    super.authProvider,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      fullName: json['fullName'] as String?,
      phone: json['phone'] as String?,
      city: json['city'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      authProvider: json['authProvider'] as String?,
    );
  }

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception("Document data is null");
    }
    return UserModel.fromJson(data);
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'city': city,
      'profileImageUrl': profileImageUrl,
      'isEmailVerified': isEmailVerified,
      'authProvider': authProvider,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
