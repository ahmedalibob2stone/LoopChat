
import '../call entities/call_entity.dart';

class SingleCallEntity extends CallEntity {
  final String callerId;
  final String callerName;
  final String callerPic;
  final String receiverId;
  final String receiverName;
  final String receiverPic;

  SingleCallEntity({
    required String callId,
    required bool hasDialled,
    required DateTime timestamp,
    required bool isVideo,
    required this.callerId,
    required this.callerName,
    required this.callerPic,
    required this.receiverId,
    required this.receiverName,
    required this.receiverPic,
    String status = 'ringing',

  }) : super(callId: callId, hasDialled: hasDialled, timestamp: timestamp, isVideo: isVideo ,  status: status,);
}


