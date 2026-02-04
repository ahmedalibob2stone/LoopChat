

import '../../../../../group/domain/entities/group_entity.dart';
import '../../../../domain/repository/contact/group/chat_group_contact_repository.dart';
import '../../../datasorce/contact/group/chat_group_contact_remote_datasource.dart';

class ChatGroupContactRepositoryImpl implements ChatGroupContactRepository {
  final ChatGroupContactRemoteDataSource remoteDataSource;

  ChatGroupContactRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Stream<List<GroupEntity>> getChatGroups() {
    return remoteDataSource.getChatGroups().map(
          (groupsModelList) => groupsModelList.map((model) => model.toEntity()).toList(),
    );
  }

  @override
  Stream<List<GroupEntity>> searchGroup({required String searchName}) {
    return remoteDataSource.searchGroup(searchName: searchName).map(
          (groupsModelList) => groupsModelList.map((model) => model.toEntity()).toList(),
    );
  }

  @override
  Future<void> archiveGroupChat({
    required String groupId,
    required String userId,
  }) async {
    return await remoteDataSource.archiveGroupChat(groupId: groupId, userId: userId);
  }

  @override
  Future<void> unarchiveGroupChat({
    required String groupId,
    required String userId,
  }) async {
    return await remoteDataSource.unarchiveGroupChat(groupId: groupId, userId: userId);}

  @override
  Stream<List<GroupEntity>> getArchivedGroups(String userId) {return remoteDataSource.getArchivedGroups(userId);}

  @override
  Stream<List<GroupEntity>> getUnarchivedGroups(String userId) {return  remoteDataSource.getUnarchivedGroups(userId);}


  @override
  Future<void> openGroupChat(String groupId) {
    return remoteDataSource.openGroupChat(groupId);
  }


  @override
  Future<void> markGroupMessagesAsSeen({
    required String groupId,
    required String uid,
  }) {
    return remoteDataSource.markGroupMessagesAsSeen(
      groupId: groupId,
      uid: uid,
    );
  }
  @override
  Future<void> deleteGroupChatMessages({
    required String groupId,    required String currentUserId,
  }) async{return  remoteDataSource.removeGroupFromMyView(groupId: groupId, currentUserId:currentUserId  );}

}
