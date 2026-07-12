import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/user_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;
  final UserRemoteDataSource userRemoteDataSource;

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.userRemoteDataSource,
  });

  @override
  Future<Either<Failure, AuthUser>> signInWithEmail(String email, String password) async {
    try {
      final credential = await authRemoteDataSource.signInWithEmail(email, password);
      final userModel = await userRemoteDataSource.getUser(credential.user!.uid);
      return Right(userModel);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'An error occurred during sign in.'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> registerWithEmail(String email, String password) async {
    try {
      final credential = await authRemoteDataSource.registerWithEmail(email, password);
      // Create a basic profile in Firestore for the new user
      final userModel = UserModel(
        uid: credential.user!.uid,
        email: email,
        isEmailVerified: true,
        authProvider: 'email',
      );
      await userRemoteDataSource.createUser(userModel);
      return Right(userModel);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'An error occurred during registration.'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await authRemoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Failed to send password reset email.'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }


  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await authRemoteDataSource.signOut();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> completeUserProfile(AuthUser updatedUser) async {
    try {
      final userModel = UserModel(
        uid: updatedUser.uid,
        email: updatedUser.email,
        fullName: updatedUser.fullName,
        phone: updatedUser.phone,
        city: updatedUser.city,
        profileImageUrl: updatedUser.profileImageUrl,
        isEmailVerified: updatedUser.isEmailVerified,
        authProvider: updatedUser.authProvider,
      );
      
      await userRemoteDataSource.updateUser(userModel);
      return Right(userModel);
    } catch (e) {
      return Left(ServerFailure("Failed to update profile: \$e"));
    }
  }

  @override
  Future<Either<Failure, String>> uploadProfileImage(File imageFile) async {
    try {
       final user = authRemoteDataSource.currentUser;
       if (user == null) {
         return const Left(AuthFailure("User is not authenticated."));
       }
       final downloadUrl = await userRemoteDataSource.uploadProfileImage(user.uid, imageFile);
       return Right(downloadUrl);
    } catch (e) {
       return Left(ServerFailure("Failed to upload image: \$e"));
    }
  }

  @override
  Future<Either<Failure, AuthUser?>> getSignedInUser() async {
    try {
      final user = authRemoteDataSource.currentUser;
      if (user != null) {
         final userModel = await userRemoteDataSource.getUser(user.uid);
         return Right(userModel);
      }
      return const Right(null);
    } catch (e) {
      // If error (e.g. user deleted in firestore but still in auth cache)
      return Left(ServerFailure(e.toString()));
    }
  }
}
