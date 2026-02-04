

class CallBaseModel {
  final String callId;
  final bool hasDialled;
  final DateTime timestamp;
  final bool isVideo;
  final String status;


  CallBaseModel({
    required this.callId,
    required this.hasDialled,
    required this.timestamp,
    required this.isVideo,
    this.status = 'ringing',



  });

  Map<String, dynamic> toMap() {
    return {
      'callId': callId,
      'hasDialled': hasDialled,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isVideo': isVideo,
      'status': status,


    };
  }

  factory CallBaseModel.fromMap(Map<String, dynamic> map) {
    return CallBaseModel(
      callId: map['callId'] ?? '',
      hasDialled: map['hasDialled'] ?? false,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      isVideo: map['isVideo'] ?? false,
      status: map['status'] ?? 'ringing',


    );
  }
}
