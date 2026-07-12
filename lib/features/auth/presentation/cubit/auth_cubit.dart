import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/entities/user.dart';

class AuthCubit extends Cubit<AuthState> {
  final GetSignedInUser getSignedInUser;
  final SignOut signOut;
  final SignInWithEmail signInWithEmail;
  final RegisterWithEmail registerWithEmail;
  final ResetPassword resetPassword;
  final CompleteUserProfile completeUserProfile;
  final UploadProfileImage uploadProfileImage;

  AuthCubit({
    required this.getSignedInUser,
    required this.signOut,
    required this.signInWithEmail,
    required this.registerWithEmail,
    required this.resetPassword,
    required this.completeUserProfile,
    required this.uploadProfileImage,
  }) : super(AuthInitial());

  Future<void> checkAuth() async {
    emit(AuthLoading());
    final result = await getSignedInUser();
    result.fold(
      (failure) => emit(Unauthenticated()),
      (user) {
        if (user != null) {
          emit(Authenticated(user));
        } else {
          emit(Unauthenticated());
        }
      },
    );
  }

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    final result = await signInWithEmail(email, password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> register(String email, String password) async {
    emit(AuthLoading());
    final result = await registerWithEmail(email, password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> logout() async {
    emit(AuthLoading());
    await signOut();
    emit(Unauthenticated());
  }

  Future<void> setupProfile(AuthUser currentUser, String fullName, String phone, String city, File? imageFile) async {
    emit(AuthLoading());
    String? imageUrl = currentUser.profileImageUrl;
    if (imageFile != null) {
      final uploadResult = await uploadProfileImage(imageFile);
      bool uploadFailed = false;
      uploadResult.fold(
        (failure) {
          emit(AuthError(failure.message));
          uploadFailed = true;
        },
        (url) => imageUrl = url,
      );
      if (uploadFailed) return;
    }

    final updatedUser = AuthUser(
      uid: currentUser.uid,
      email: currentUser.email,
      fullName: fullName,
      phone: phone,
      city: city,
      profileImageUrl: imageUrl,
      isEmailVerified: currentUser.isEmailVerified,
      authProvider: currentUser.authProvider,
    );

    final completeResult = await completeUserProfile(updatedUser);
    completeResult.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> resetUserPassword(String email) async {
    emit(AuthLoading());
    final result = await resetPassword(email);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(AuthInitial()),
    );
  }
}
