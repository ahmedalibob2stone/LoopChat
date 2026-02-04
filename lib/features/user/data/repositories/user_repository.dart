import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';


import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/interface_user_repository.dart';
import '../datasources/user_remote_data_source.dart';

class UserRepository implements IUserRepository {
  final UserRemoteDataSource remoteDataSource;
  final FirebaseAuth auth;

  UserRepository({required this.remoteDataSource,required this.auth});



    @override
    Stream<UserEntity?> myData() {
      return auth.authStateChanges().asyncExpand((user) {
        if (user == null) return Stream.value(null);
        return remoteDataSource.currentUserStream(user.uid)
            .map((model) => model?.toEntity());
      });
    }

  @override
  Future<bool> isUserExists(String uid) {
    return remoteDataSource.isUserExists(uid);
  }

  @override
  Future<String> uploadProfile(String uid, File file) {
    return remoteDataSource.uploadProfile(uid, file);
  }


  @override
  Future<void> saveUser(UserEntity user) {
    final data = {
      "uid": user.uid,
      "name": user.name,
      "profile": user.profile,
      "isOnline": user.isOnline,
      "lastSeen": user.lastSeen,
      "phoneNumber": user.phoneNumber,
      "groupId": user.groupId,
      "statu": user.statu,
      "blockedUsers": user.blockedUsers,
      "isBlocked": user.isBlocked,
    };

    return remoteDataSource.saveUser(user.uid, data);
  }

  @override
  Stream<UserEntity> getUserById(String uid) {
    return remoteDataSource.getUserById(uid).map((model) => model.toEntity());
  }




  @override
  Future<void> addUserName(String name,String currentUserId) {
    return remoteDataSource.addUserName(name,currentUserId);
  }

  @override
  Future<void> addUserStatus(String status,String currentUserId) {
    return remoteDataSource.addUserStatus(status,currentUserId);
  }

  @override
  Future<void> addUserProfilePicture(File file,String currentUserId) {
    return remoteDataSource.addUserProfilePicture(file,currentUserId);
  }
  @override

  Future<void> updateUserName(String currentUserId, String name) async {
    return remoteDataSource.updateUserName(currentUserId, name);
  }
  @override

  Future<void> updateUserStatus(String currentUserId, String status) async {
    return remoteDataSource.updateUserStatus(currentUserId, status);
  }
  @override

  Future<void> updateUserProfilePicture(String currentUserId, File file) async {
    return remoteDataSource.updateUserProfilePicture(currentUserId, file);

  }

}