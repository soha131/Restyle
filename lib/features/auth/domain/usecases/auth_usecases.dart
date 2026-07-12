import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmail {
  final AuthRepository repository;
  SignInWithEmail(this.repository);

  Future<Either<Failure, AuthUser>> call(String email, String password) {
    return repository.signInWithEmail(email, password);
  }
}

class RegisterWithEmail {
  final AuthRepository repository;
  RegisterWithEmail(this.repository);

  Future<Either<Failure, AuthUser>> call(String email, String password) {
    return repository.registerWithEmail(email, password);
  }
}


class ResetPassword {
  final AuthRepository repository;
  ResetPassword(this.repository);

  Future<Either<Failure, void>> call(String email) {
    return repository.resetPassword(email);
  }
}

class GetSignedInUser {
  final AuthRepository repository;
  GetSignedInUser(this.repository);

  Future<Either<Failure, AuthUser?>> call() {
    return repository.getSignedInUser();
  }
}

class SignOut {
  final AuthRepository repository;
  SignOut(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.signOut();
  }
}

class CompleteUserProfile {
  final AuthRepository repository;
  CompleteUserProfile(this.repository);

  Future<Either<Failure, AuthUser>> call(AuthUser updatedUser) {
    return repository.completeUserProfile(updatedUser);
  }
}

class UploadProfileImage {
  final AuthRepository repository;
  UploadProfileImage(this.repository);

  Future<Either<Failure, String>> call(File imageFile) {
    return repository.uploadProfileImage(imageFile);
  }
}
