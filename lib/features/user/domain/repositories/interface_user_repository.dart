import 'dart:io';
import '../entities/user_entity.dart';


abstract class IUserRepository {

  Stream<UserEntity?> myData();
  Stream<UserEntity> getUserById(String uid);



  Future<void> addUserName(String name,String currentUserId);

  Future<void> addUserStatus(String status,String currentUserId);

  Future<void> addUserProfilePicture(File file,String currentUserId);


  Future<bool> isUserExists(String uid);
  Future<String> uploadProfile(String uid, File file);
  Future<void> saveUser(UserEntity user);



  Future<void> updateUserName(String currentUserId, String name);

  Future<void> updateUserStatus(String currentUserId, String status);

  Future<void> updateUserProfilePicture(String currentUserId, File file) ;
}
