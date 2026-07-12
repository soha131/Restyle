import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthUser>> signInWithEmail(String email, String password);
  Future<Either<Failure, AuthUser>> registerWithEmail(String email, String password);
  Future<Either<Failure, void>> resetPassword(String email);
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, AuthUser>> completeUserProfile(AuthUser updatedUser);
  Future<Either<Failure, String>> uploadProfileImage(File imageFile);
  Future<Either<Failure, AuthUser?>> getSignedInUser();
}
