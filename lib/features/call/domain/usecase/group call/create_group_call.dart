
import 'package:uuid/uuid.dart';
import '../../../core/utils/agora_uid_mapp.dart';
import '../../entites/group call/group_call_entity.dart';
import '../../repository/agora_repository.dart';
import '../../repository/call_repository.dart';

class CreateGroupCall {
  final CallRepository repository;
  final AgoraRepository repo;

  CreateGroupCall(this.repository,this.repo);

  Future<Map<String, dynamic>> execute({
    required bool isVideo,
    required String groupId,
    required String groupName,
    required List<String> membersUid,
    required List<String> acceptedMembers,
    required List<String> declinedMembers,
    required String currentUserUid,
    required String groupPic,
  }) async {
    final int localAgoraUid = getAgoraUidFromFirebaseUid(currentUserUid);

    final entity = GroupCallEntity(
      callId: '',
      hasDialled: true,
      timestamp: DateTime.now(),
      isVideo: isVideo,
      groupId: groupId,
      groupName: groupName,
      membersUid: membersUid,
      acceptedMembers: acceptedMembers,
      declinedMembers: declinedMembers, callerId: currentUserUid, groupPic: groupPic,
    );

    final token = await repo.getAgoraToken(channelId: entity.callId, uid: localAgoraUid);

    await repository.createGroupCall(entity);

    return {
      'callId': entity.callId,
      'token': token,
      'localAgoraUid': localAgoraUid,
    };
  }
}