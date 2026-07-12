import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user_model.dart';
import 'package:path/path.dart' as path;

abstract class UserRemoteDataSource {
  Future<UserModel> getUser(String uid);
  Future<void> createUser(UserModel user);
  Future<void> updateUser(UserModel user);
  Future<String> uploadProfileImage(String uid, File imageFile);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  UserRemoteDataSourceImpl({
    required this.firestore,
    required this.storage,
  });

  @override
  Future<UserModel> getUser(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromDocument(doc);
    } else {
      throw Exception('User not found');
    }
  }

  @override
  Future<void> createUser(UserModel user) async {
    await firestore.collection('users').doc(user.uid).set(user.toJson());
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await firestore.collection('users').doc(user.uid).update(user.toJson());
  }

  @override
  Future<String> uploadProfileImage(String uid, File imageFile) async {
    final fileExtension = path.extension(imageFile.path);
    final fileName = '${uid}_profile$fileExtension';
    final ref = storage.ref().child('profile_images').child(fileName);

    final uploadTask = await ref.putFile(imageFile);
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    
    return downloadUrl;
  }
}
