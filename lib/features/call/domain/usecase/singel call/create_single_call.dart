

import 'package:uuid/uuid.dart';

import '../../../core/utils/agora_uid_mapp.dart';
import '../../entites/singel call/single_call_entity.dart';
import '../../repository/agora_repository.dart';
import '../../repository/call_repository.dart';


class CreateSingleCall {
  final CallRepository repository;
  final AgoraRepository repo;

  CreateSingleCall(this.repository, this.repo);

  Future<Map<String, dynamic>> execute({
    required bool isVideo,
    required String callerId,
    required String callerName,
    required String callerPic,
    required String receiverId,
    required String receiverName,
    required String receiverPic,
    required String currentUserUid,

  }) async {
    final int localAgoraUid = getAgoraUidFromFirebaseUid(currentUserUid);
  final callId = const Uuid().v1();

    final entity = SingleCallEntity(
      callId: callId,
      hasDialled: true,
      timestamp: DateTime.now(),
      isVideo: isVideo,
      callerId: callerId,
      callerName: callerName,
      callerPic: callerPic,
      receiverId: receiverId,
      receiverName: receiverName,
      receiverPic: receiverPic,
      status: 'ringing',
    );

    await repository.createSingleCall(entity);

    final token = await repo.getAgoraToken(channelId: callId, uid: localAgoraUid);

    return {
      'callId': entity.callId,
      'token': token,
      'localAgoraUid': localAgoraUid,
    };
  }
}
