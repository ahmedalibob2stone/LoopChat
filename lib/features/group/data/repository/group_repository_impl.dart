import 'dart:io';


import '../../../user/domain/entities/user_entity.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/repository/group_repository.dart';
import '../datasource/create_group_remote_datasource.dart';
import '../datasource/group_info_remote_datasource.dart';
import '../datasource/manage_group_remote_datasource.dart';


 class GroupRepositoryImpl implements IGroupRepository {

  final CreateGroupRemoteDatasource createGroupRemoteDatasource;
  final GroupInfoRemoteDataSource groupInfoRemoteDataSource;
  final ManageMembersRemoteDataSource manageMembersRemoteDataSource;
  GroupRepositoryImpl({
    required this.createGroupRemoteDatasource,
    required this.groupInfoRemoteDataSource,
    required this.manageMembersRemoteDataSource,
  });

  @override
  Future<void> createGroup({
    required String name,
    required File profile,
    required List<UserEntity> selectedContacts,
    required final String curentUserUid,
    required String currentUserCountry,

  }) async {
    return await createGroupRemoteDatasource.createGroup(
        name:name, profile:profile,
        //   currentUserPhone: currentUserPhone,
        currentUserCountry: currentUserCountry,
        selectedUsers: selectedContacts, currentUserUid: curentUserUid

    );
  }
  @override
  Future<GroupEntity> getGroupById(String groupId) async{
    final groupModel = await groupInfoRemoteDataSource.getGroupById(groupId);
    return groupModel.toEntity();
  }

  @override
  Stream<GroupEntity> getGroupData(String groupId) {
    return groupInfoRemoteDataSource.getGroupData(groupId).map(
          (groupModel) => groupModel.toEntity(),
    );
  }

  @override
  Future<void> deleteGroup(String groupId,String currentUserId) async{
    return manageMembersRemoteDataSource.deleteGroup( groupId,currentUserId);
  }

  @override
  Future<void> deleteProfileGroup(String groupId) async{
    return manageMembersRemoteDataSource.deleteProfileGroup( groupId);

  }

  Future<String> addPofileGroupe(File file) async{
    return createGroupRemoteDatasource.addPofileGroupe(file);
  }
  @override

  Future<void> addUsersToGroup({
    required List<UserEntity> selectedContacts,
    required String groupId,
    required String currentUserCountry,

  }) async {
    return await manageMembersRemoteDataSource.addUsersToGroup(selectedContacts, groupId);
  }

  @override
  Future<void> deleteMemberFromGroup({
    required String groupId, required String memberId,required String currentUserId}
      ) async {
    return await manageMembersRemoteDataSource.deleteMemberFromGroup(groupId, memberId,currentUserId);
  }

  @override
  Future<String> getAdminUid(String groupId) {
    return groupInfoRemoteDataSource.getAdminUid(groupId);
  }

  @override
  Future<String?> getUserIdByPhone(String phoneNumber) async{
    return groupInfoRemoteDataSource.getUserIdByPhone(phoneNumber);
  }

  @override
  Future<void> addAdmin(String groupId, String userIdToAdd,String currentUserId) {
    return manageMembersRemoteDataSource.addAdmin(groupId, userIdToAdd,currentUserId);
  }

  @override
  Future<void> removeAdmin(String groupId, String userIdToRemove,String currentUserId) {
    return manageMembersRemoteDataSource.removeAdmin(groupId, userIdToRemove,currentUserId);
  }
  @override

  Future<void> leaveGroup(String groupId,String currentUserId) async{
    return manageMembersRemoteDataSource.leaveGroup(groupId,currentUserId);
  }

  @override
  Future<void> updateGroupNameAndImage({required String groupId,
    String? newName, File? newProfileImage,
    required String  currentUserId,
  }) {
    return groupInfoRemoteDataSource.updateGroupNameAndImage(
      groupId: groupId,
      newName: newName,
      newProfileImage: newProfileImage, currentUserId:currentUserId,
    );
  }

  @override
  Future<void> deleteGroupChatMessages() {
    // TODO: implement deleteGroupChatMessages
    throw UnimplementedError();
  }




}

