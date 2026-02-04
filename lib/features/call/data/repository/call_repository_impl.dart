import '../../domain/entites/call entities/call_entity.dart';
import '../../domain/entites/group call/group_call_entity.dart';
import '../../domain/entites/singel call/single_call_entity.dart';
import '../../domain/repository/call_repository.dart';
import '../datasorce/group call/group_call_remote_datasorce.dart';
import '../datasorce/singel call/singel_call_remote_datasorce.dart';
import '../model/group call/group_call_model.dart';
import '../model/singel call/singel_call_model.dart';


class CallRepositoryImpl implements CallRepository {
  GroupCallRemoteDataSource _groupCallRemoteDataSource;
  SingelCallRemoteDataSource _singelCallRemoteDataSource;

  CallRepositoryImpl(this._groupCallRemoteDataSource,this._singelCallRemoteDataSource);

  @override
  Future<void> createSingleCall(SingleCallEntity entity) async {
    final model = SingleCallModel.fromEntity(entity);
    await _singelCallRemoteDataSource.createSingleCall(model);
  }

  @override
  Stream<SingleCallEntity?> getIncomingCall(String currentUserId) {
    return _singelCallRemoteDataSource.getIncomingCall(currentUserId).map((model) {
      if (model == null) return null;
      return model.toEntity();
    });
  }

  Stream<GroupCallEntity?> getIncomingGroupCall(String currentUserId,String groupId) {
    return _groupCallRemoteDataSource
        .getIncomingGroupCall(currentUserId,groupId)
        .map((model) {
      if (model == null) return null;
      return model.toEntity();
    });
  }



  @override
  Future<void> deleteSingleCall(String callId,String callerId) async {
    await _singelCallRemoteDataSource.deleteSingleCall(callId, callerId, );
  }


  @override
  Stream<List<SingleCallEntity>> getAllSingleCalls(String userId) {
    return _singelCallRemoteDataSource
        .getAllSingleCallsStream(userId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }
  @override
  Stream<List<GroupCallEntity>> getAllGroupCalls(String currentUserId) {
    return _groupCallRemoteDataSource
        .getAllGroupCallsStream(currentUserId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }
  @override

  Future<void> cancelCall(String callId,String callerId,String receiverId)async{
    return _singelCallRemoteDataSource.cancelCall(callId,callerId,receiverId);
  }
  @override

  Future<void> declineCall( String callId,String callerId,String receiverId,)
  async{
    return _singelCallRemoteDataSource.declineCall(callId,callerId,receiverId);
  }
  @override

  Future<void> acceptCall(String callId,String callerId, String receiverId,)
  async{
    return _singelCallRemoteDataSource.acceptCall(callId,callerId,receiverId);
  }
  @override
  Future<void> createGroupCall(GroupCallEntity entity) async {
    final model = GroupCallModel.fromEntity(entity);
    await _groupCallRemoteDataSource.createGroupCall(model);
  }
  @override
  Future<void> updateGroupCallMembers(
      String callId,
     {

        required List<String> acceptedMembers,
        required List<String> declinedMembers,
        required  String GroupId

      }) async{
    return _groupCallRemoteDataSource.updateGroupCallMembers( callId,acceptedMembers:
    acceptedMembers, declinedMembers: declinedMembers, GroupId:GroupId);
  }
  Future<void> updateGroupCallStatus(String callId, String status,String groupId) async {
    return _groupCallRemoteDataSource.updateGroupCallStatus(callId,status,groupId);
  }
  Future<void> cancelGroupCall(String callId, String groupId) async{
    return _groupCallRemoteDataSource.cancelGroupCall(callId,groupId);
  }
  Future<GroupCallModel?> getGroupCallById(String callId,String groupId) async{
    return _groupCallRemoteDataSource.getGroupCallById(callId,groupId);
  }
  @override
  Future<void> deleteGroupCallForUser({
    required String userId,
    required String callId,
  }) async{
    return _groupCallRemoteDataSource.deleteGroupCallForUser( userId:userId,callId: callId);
  }
}
