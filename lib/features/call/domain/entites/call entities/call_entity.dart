enum CallStatus { ringing, accepted,connecting, connected, declined, ended }

abstract class CallEntity {
    final String callId;
    final bool hasDialled;
    final DateTime timestamp;
    final bool isVideo;
    final String status;

    CallEntity({
      required this.callId,
      required this.hasDialled,
      required this.timestamp,
      required this.isVideo,
      this.status = 'ringing',

    });
  }