

class ParticipantGroupState {
  final int uid;
  final String displayName;
  final String? photoUrl;
  final bool isVideoEnabled;
  final bool isAudioEnabled;
  final bool isMutedLocally;
  final bool isSpeakerLocally;
  final bool isFrontCamera;
  final String callerId;
  final DateTime lastSeen;
  final String hasAcceptedCall;

  ParticipantGroupState({
    required this.uid,
    required this.displayName,
    this.photoUrl,
    required this.callerId,
    this.isVideoEnabled = true,
    this.isAudioEnabled = true,
    this.isMutedLocally = false,
    this.isSpeakerLocally=false,
    this.isFrontCamera=true,
    required this.hasAcceptedCall,

    DateTime? lastSeen,
  }) : lastSeen = lastSeen ?? DateTime.now();

  ParticipantGroupState copyWith({
    String? photoUrl,
    String? callerId,
    bool? isVideoEnabled,
    bool? isAudioEnabled,
    bool? isMutedLocally,
    bool? isSpeakerLocally,
    DateTime? lastSeen,
    bool? isFrontCamera,
    String? hasAcceptedCall,

  }) {
    return ParticipantGroupState(
      uid: uid,
      displayName: displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      callerId:callerId ??this.callerId,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      isAudioEnabled: isAudioEnabled ?? this.isAudioEnabled,
      isMutedLocally: isMutedLocally ?? this.isMutedLocally,
      isSpeakerLocally:isSpeakerLocally ?? this.isSpeakerLocally,
      isFrontCamera:isFrontCamera ?? this.isFrontCamera,
      lastSeen: lastSeen ?? this.lastSeen,
      hasAcceptedCall: hasAcceptedCall ?? this.hasAcceptedCall,


    );
  }
}
