import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final String uid;
  final String email;
  final String? fullName;
  final String? phone;
  final String? city;
  final String? profileImageUrl;
  final bool isEmailVerified;
  final String? authProvider;

  const AuthUser({
    required this.uid,
    required this.email,
    this.fullName,
    this.phone,
    this.city,
    this.profileImageUrl,
    this.isEmailVerified = false,
    this.authProvider,
  });

  @override
  List<Object?> get props => [
        uid,
        email,
        fullName,
        phone,
        city,
        profileImageUrl,
        isEmailVerified,
        authProvider,
      ];
}
