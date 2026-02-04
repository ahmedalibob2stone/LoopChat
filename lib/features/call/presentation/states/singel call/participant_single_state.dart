class ParticipantState {
  final int uid;
  final String displayName;
  final String? photoUrl;
  final bool isVideoEnabled;
  final bool isAudioEnabled;
  final bool isMutedLocally;
  final DateTime lastSeen;

  ParticipantState({
    required this.uid,
    required this.displayName,
    this.photoUrl,
    this.isVideoEnabled = true,
    this.isAudioEnabled = true,
    this.isMutedLocally = false,
    DateTime? lastSeen,
  }) : lastSeen = lastSeen ?? DateTime.now();

  ParticipantState copyWith({
    String? photoUrl,
    bool? isVideoEnabled,
    bool? isAudioEnabled,
    bool? isMutedLocally,
    DateTime? lastSeen,
  }) {
    return ParticipantState(
      uid: uid,
      displayName: displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      isAudioEnabled: isAudioEnabled ?? this.isAudioEnabled,
      isMutedLocally: isMutedLocally ?? this.isMutedLocally,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}
