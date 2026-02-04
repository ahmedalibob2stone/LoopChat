  import '../../../domain/entites/group call/group_call_entity.dart';
  import '../call model/call_base_model.dart';

  class GroupCallModel extends CallBaseModel {
    final String groupId;
    final String groupName;
    final List<String> membersUid;
    final List<String> acceptedMembers;
    final List<String> declinedMembers;
    final String callerId;
    final String groupPic;


    GroupCallModel({
      required String callId,
      required bool hasDialled,
      required DateTime timestamp,
      required bool isVideo,
      required this.groupId,
      required this.groupName,
      required this.membersUid,
      required this.callerId,
      required this.groupPic,

      this.acceptedMembers = const [],
      this.declinedMembers = const [],
      String status = 'ringing',
    }) : super(
      callId: callId,
      hasDialled: hasDialled,
      timestamp: timestamp,
      isVideo: isVideo,
      status: status,
    );

    factory GroupCallModel.fromEntity(GroupCallEntity entity) {
      return GroupCallModel(
        callId: entity.callId,
        hasDialled: entity.hasDialled,
        timestamp: entity.timestamp,
        isVideo: entity.isVideo,
        groupId: entity.groupId,
        groupName: entity.groupName,
        membersUid: entity.membersUid,
        acceptedMembers: entity.acceptedMembers,
        declinedMembers: entity.declinedMembers,
        callerId: entity.callerId,
        groupPic: entity.groupPic,

        status: entity.status,
      );
    }

    GroupCallEntity toEntity() {
      return GroupCallEntity(
        callId: callId,
        hasDialled: hasDialled,
        timestamp: timestamp,
        isVideo: isVideo,
        groupId: groupId,
        groupName: groupName,
        membersUid: membersUid,
        acceptedMembers: acceptedMembers,
        declinedMembers: declinedMembers,
        callerId: callerId,
        status: status,
          groupPic:groupPic,
      );
    }

    factory GroupCallModel.fromMap(Map<String, dynamic> map) {
      return GroupCallModel(
        callId: map['callId'] ?? '',
        hasDialled: map['hasDialled'] ?? false,
        timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
        isVideo: map['isVideo'] ?? false,
        groupId: map['groupId'] ?? '',
        groupName: map['groupName'] ?? '',
        membersUid: List<String>.from(map['membersUid'] ?? []),
        acceptedMembers: List<String>.from(map['acceptedMembers'] ?? []),
        declinedMembers: List<String>.from(map['declinedMembers'] ?? []),
        callerId: map['callerId'] ?? '',
        status: map['status'] ?? 'ringing',
        groupPic: map['groupPic'] ?? '',
      );
    }

    @override
    Map<String, dynamic> toMap() {
      return {
        ...super.toMap(),
        'groupId': groupId,
        'groupName': groupName,
        'membersUid': membersUid,
        'acceptedMembers': acceptedMembers,
        'declinedMembers': declinedMembers,
        'callerId': callerId,
        'status': status,
        'groupPic':groupPic,
      };
    }
  }
