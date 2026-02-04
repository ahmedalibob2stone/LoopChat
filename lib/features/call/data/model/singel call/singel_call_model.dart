import '../../../domain/entites/singel call/single_call_entity.dart';
import '../call model/call_base_model.dart';

class SingleCallModel extends CallBaseModel {
  final String callerId;
  final String callerName;
  final String callerPic;
  final String receiverId;
  final String receiverName;
  final String receiverPic;

  SingleCallModel({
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

  }) : super(callId: callId, hasDialled: hasDialled, timestamp: timestamp, isVideo: isVideo ,
    status: status,
  );

  factory SingleCallModel.fromEntity(SingleCallEntity entity) {
    return SingleCallModel(
      callId: entity.callId,
      hasDialled: entity.hasDialled,
      timestamp: entity.timestamp,
      isVideo: entity.isVideo,
      callerId: entity.callerId,
      callerName: entity.callerName,
      callerPic: entity.callerPic,
      receiverId: entity.receiverId,
      receiverName: entity.receiverName,
      receiverPic: entity.receiverPic,
      status: entity.status,
    );
  }

  SingleCallEntity toEntity() {
    return SingleCallEntity(
      callId: callId,
      hasDialled: hasDialled,
      timestamp: timestamp,
      isVideo: isVideo,
      callerId: callerId,
      callerName: callerName,
      callerPic: callerPic,
      receiverId: receiverId,
      receiverName: receiverName,
      receiverPic: receiverPic,
      status: status,
    );
  }
  SingleCallModel copyWith({
    String? callId,
    bool? hasDialled,
    DateTime? timestamp,
    bool? isVideo,
    String? callerId,
    String? callerName,
    String? callerPic,
    String? receiverId,
    String? receiverName,
    String? receiverPic,
    String? status,

  }) {
    return SingleCallModel(
      callId: callId ?? this.callId,
      hasDialled: hasDialled ?? this.hasDialled,
      timestamp: timestamp ?? this.timestamp,
      isVideo: isVideo ?? this.isVideo,
      callerId: callerId ?? this.callerId,
      callerName: callerName ?? this.callerName,
      callerPic: callerPic ?? this.callerPic,
      receiverId: receiverId ?? this.receiverId,
      receiverName: receiverName ?? this.receiverName,
      receiverPic: receiverPic ?? this.receiverPic,
      status: status ?? this.status,

    );
  }

  factory SingleCallModel.fromMap(Map<String, dynamic> map) {
    return SingleCallModel(
      callId: map['callId'] ?? '',
      hasDialled: map['hasDialled'] ?? false,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      isVideo: map['isVideo'] ?? false,
      callerId: map['callerId'] ?? '',
      callerName: map['callerName'] ?? '',
      callerPic: map['callerPic'] ?? '',
      receiverId: map['receiverId'] ?? '',
      receiverName: map['receiverName'] ?? '',
      receiverPic: map['receiverPic'] ?? '',
      status: map['status'] ?? 'ringing',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      ...super.toMap(),
      'callerId': callerId,
      'callerName': callerName,
      'callerPic': callerPic,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'receiverPic': receiverPic,
      'status': status,
    };
  }
}
