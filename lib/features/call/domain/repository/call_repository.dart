

import '../../data/model/group call/group_call_model.dart';
import '../entites/call entities/call_entity.dart';
import '../entites/group call/group_call_entity.dart';
import '../entites/singel call/single_call_entity.dart';

abstract class CallRepository {
  Future<void> createSingleCall(SingleCallEntity entity);

  Future<void> createGroupCall(GroupCallEntity entity);
  Stream<SingleCallEntity?> getIncomingCall(String currentUserId);
  Future<void> deleteSingleCall(String callId,String callerId);

  Future<void> cancelCall( String callId,String callerId,String receiverId,
      );
  Stream<GroupCallEntity?> getIncomingGroupCall(String currentUserId,String groupId) ;
  Future<void> declineCall(String callId,String callerId, String receiverId);
  Future<void> acceptCall( String callId,String callerId, String receiverId,
      );
  Future<void> updateGroupCallStatus(String callId,  String status,String groupId) ;
  Future<void> updateGroupCallMembers(
      String callId,

      {
        required List<String> acceptedMembers,
        required List<String> declinedMembers,
        required  String GroupId

      });
  Future<void> cancelGroupCall(String callId, String groupId);
  Future<GroupCallModel?> getGroupCallById(String callId, String groupId);
  Stream<List<SingleCallEntity>> getAllSingleCalls(String userId);
  Stream<List<GroupCallEntity>> getAllGroupCalls(String currentUserId);
  Future<void> deleteGroupCallForUser({
     required String userId,
    required String callId,

        }) ;
}