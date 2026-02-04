import '../call entities/call_entity.dart';

class GroupCallEntity extends CallEntity {
  final String groupId;
  final String groupName;
  final List<String> membersUid;
  final List<String> acceptedMembers;
  final List<String> declinedMembers;
  final String callerId;
  final String groupPic;
  GroupCallEntity({
    required String callId,
    required bool hasDialled,
    required DateTime timestamp,
    required bool isVideo,
    required this.groupId,
    required this.groupName,
    required this.membersUid,
    required this.acceptedMembers,
    required this.declinedMembers,
    required this.callerId,
    required this.groupPic,
    String status = 'ringing',


  }) : super(callId: callId, hasDialled: hasDialled, timestamp: timestamp, isVideo: isVideo,
   status: status,

  );
}
