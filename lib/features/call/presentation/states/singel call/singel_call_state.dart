import 'package:loopchat/features/call/presentation/states/singel%20call/participant_single_state.dart';

import '../../../domain/entites/call entities/call_entity.dart';
enum CallSingleStatus { ringing, connecting, connected, ended }

class SingelCallSessionState {
  final bool isLoading;
  final String? error;
  final String? token;
  final CallEntity? activeCall;
  final bool isVideo;
  final Duration callDuration;
  final CallSingleStatus callSingleStatus;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isCameraOn;
  final bool isLocalPreviewVisible;
  final Map<int, ParticipantState> participants;
  final bool cameraEffectsEnabled;
  final bool ipProtectionEnabled;
   final int localAgoraUid;
  final String? callId;

  const SingelCallSessionState({
    this.isLoading = false,
    this.error,
    this.token,
    this.activeCall,
    this.isVideo = false,
    this.callDuration = Duration.zero,
    this.callSingleStatus = CallSingleStatus.ended,
    this.isMuted = false,
    this.isSpeakerOn = true,
    this.isCameraOn = true,
    this.isLocalPreviewVisible = true,
    this.participants = const {},
    this.cameraEffectsEnabled = true,
    this.ipProtectionEnabled = true,
    this.localAgoraUid=0,
    this.callId,
  });

  SingelCallSessionState copyWith({
    bool? isLoading,
    String? error,
    String? token,
    CallEntity? activeCall,
    bool? isVideo,
    Duration? callDuration,
    CallSingleStatus? callSingleStatus,
    bool? isMuted,
    bool? isSpeakerOn,
    bool? isCameraOn,
    bool? isLocalPreviewVisible,
    Map<int, ParticipantState>? participants,
    bool? cameraEffectsEnabled,
    bool? ipProtectionEnabled,
    int ?localAgoraUid,
    String? callId

  }) {
    return SingelCallSessionState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      token: token ?? this.token,
      activeCall: activeCall ?? this.activeCall,
      isVideo: isVideo ?? this.isVideo,
      callDuration: callDuration ?? this.callDuration,
      callSingleStatus: callSingleStatus ?? this.callSingleStatus,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      isLocalPreviewVisible: isLocalPreviewVisible ?? this.isLocalPreviewVisible,
      participants: participants ?? this.participants,
      cameraEffectsEnabled: cameraEffectsEnabled ?? this.cameraEffectsEnabled,
      ipProtectionEnabled: ipProtectionEnabled ?? this.ipProtectionEnabled,
      localAgoraUid: localAgoraUid ?? this.localAgoraUid,
      callId: callId ?? this.callId,


    );
  }
}