import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/firebase_storage_repository.dart';
import '../user_model/user_model.dart';

class UserRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorageRepository storageRepository;

  UserRemoteDataSource({
    required this.firestore,
    required this.storageRepository,
  });
  Stream<UserModel> getUserById(String uid) {
    return firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();   if (data == null) {
        throw Exception("User not found");
      }
      return UserModel.fromMap(data);
    });
  }



  Future<void> addUserName(String name,String currentUserId) async {
    final uid = currentUserId;
    await firestore.collection('users').doc(uid).set({'name': name}, SetOptions(merge: true));

  }


  Future<void> addUserStatus(String status,String currentUserId) async {
    final uid = currentUserId;
    await firestore.collection('users').doc(uid).set(
        { 'statu': status,},SetOptions(merge: true)
    );
  }

  Future<void> addUserProfilePicture(File file,String currentUserId) async {
    final uid = currentUserId;
    final imageUrl = await storageRepository.storeFiletofirstorage(
      'users/$uid/Profile/$uid',
      file,
    );
    await firestore.collection('users').doc(uid).set(
        ({'profile': imageUrl}),SetOptions(merge: true)
    );
  }

  Stream<UserModel?> currentUserStream(String currentUerUid) {
    return firestore.collection('users').doc(currentUerUid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return UserModel.fromMap(data);
    });
  }





  Future<bool> isUserExists(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    return doc.exists;
  }

  Future<String> uploadProfile(String uid, File file) async {
    return await storageRepository.storeFiletofirstorage(
      'users/$uid/Profile/$uid',
      file,
    );
  }

  Future<void> saveUser(String uid, Map<String, dynamic> data) async {
    await firestore.collection('users').doc(uid).set(
      data,
      SetOptions(merge: true),
    );
  }
  Future<void> updateUserName(String currentUserId, String name) async {

    final docRef = firestore.collection('users').doc(currentUserId);
    await docRef.update({'name': name});
  }

  Future<void> updateUserStatus(String currentUserId, String status) async {


    final docRef = firestore.collection('users').doc(currentUserId);
    await docRef.update({'statu': status});
  }


  Future<void> updateUserProfilePicture(String currentUserId, File file) async {
    final imageUrl = await storageRepository.storeFiletofirstorage(
      'users/$currentUserId/Profile/$currentUserId',
      file,
    );

    final docRef = firestore.collection('users').doc(currentUserId);
    await docRef.update({'profile': imageUrl});
  }



}