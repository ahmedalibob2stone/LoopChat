import 'package:loopchat/features/call/presentation/states/group%20call/paticipant_group_state.dart';

import '../../../domain/entites/group call/group_call_entity.dart';

enum CallGroupStatus { ringing, connecting, connected, ended }

class GroupCallState {
  final bool isLoading;
  final String? error;
  final String? token;
  final GroupCallEntity? activeCall;
  final bool isVideo;
  final Duration callDuration;
  final CallGroupStatus callStatus;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isCameraOn;
  final bool isLocalPreviewVisible;
  final Map<int, ParticipantGroupState> participants;
  final bool cameraEffectsEnabled;
  final bool ipProtectionEnabled;

  int ringingTextCounter;

  GroupCallState({
    this.isLoading = false,
    this.error,
    this.token,
    this.activeCall,
    this.isVideo = true,
    this.callDuration = Duration.zero,
    this.callStatus = CallGroupStatus.ended,
    this.isMuted = false,
    this.isSpeakerOn = true,
    this.isCameraOn = true,
    this.isLocalPreviewVisible = true,
    this.participants = const {},
    this.cameraEffectsEnabled = true,
    this.ipProtectionEnabled = true,
    this.ringingTextCounter = 0,
  });

  GroupCallState copyWith({
    bool? isLoading,
    String? error,
    String? token,
    GroupCallEntity? activeCall,
    bool? isVideo,
    Duration? callDuration,
    CallGroupStatus? callStatus,
    bool? isMuted,
    bool? isSpeakerOn,
    bool? isCameraOn,
    bool? isLocalPreviewVisible,
    Map<int, ParticipantGroupState>? participants,
    bool? cameraEffectsEnabled,
    bool? ipProtectionEnabled,
    int? ringingTextCounter,
  }) {
    return GroupCallState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      token: token ?? this.token,
      activeCall: activeCall ?? this.activeCall,
      isVideo: isVideo ?? this.isVideo,
      callDuration: callDuration ?? this.callDuration,
      callStatus: callStatus ?? this.callStatus,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      isLocalPreviewVisible: isLocalPreviewVisible ?? this.isLocalPreviewVisible,
      participants: participants ?? this.participants,
      cameraEffectsEnabled: cameraEffectsEnabled ?? this.cameraEffectsEnabled,
      ipProtectionEnabled: ipProtectionEnabled ?? this.ipProtectionEnabled,
      ringingTextCounter: ringingTextCounter ?? this.ringingTextCounter,
    );
  }
}
