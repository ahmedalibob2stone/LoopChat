import 'dart:io';


import '../../../user/domain/entities/user_entity.dart';
import '../entities/group_entity.dart';

abstract class IGroupRepository {
  Future<void> createGroup({
    required String name,
    required File profile,
    required List<UserEntity> selectedContacts,
    required final String curentUserUid,
    required String currentUserCountry,

  });
  Future<GroupEntity> getGroupById(String groupId);
  Future<void> deleteGroup(String groupId,String currentUserId) ;

  Stream<GroupEntity> getGroupData(String groupId);


  Future<void> addUsersToGroup({required  List<UserEntity> selectedContacts,

    required String groupId,
   required String currentUserCountry,

  });
  Future<void> deleteProfileGroup(String groupId);
  Future<void> deleteMemberFromGroup(
      {
        required String groupId, required String memberId,required String currentUserId});
  Future<String> getAdminUid(String groupId);
  Future<String?> getUserIdByPhone(String phoneNumber);
  Future<void> addAdmin(String groupId, String userIdToAdd,String currentUserId);
  Future<void> removeAdmin(String groupId, String userIdToRemove,String currentUserId);
  Future<void> leaveGroup(String groupId,String currentUserId);
  Future<void> updateGroupNameAndImage({
    required String groupId,
    String? newName, File? newProfileImage,
    required String  currentUserId,  });
  Future<String> addPofileGroupe(File file) ;
  Future<void> deleteGroupChatMessages();
}

