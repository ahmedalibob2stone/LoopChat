import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/cupertino.dart';

import '../../../core/utils/agora_uid_mapp.dart';
import '../../../core/utils/agora_utils.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/utils/network_monitor.dart';
import '../../../domain/entites/call entities/call_entity.dart';
import '../../../domain/entites/group call/group_call_entity.dart';
import '../../../domain/usecase/agora/get_agora_token_ussecase.dart';
import '../../../domain/usecase/agora/initialize_engine_usecase.dart';
import '../../../domain/usecase/agora/join_channel_usecase.dart';
import '../../../domain/usecase/agora/leave_channel_usecase.dart';
import '../../../domain/usecase/agora/register_eventhandel_usecase.dart';
import '../../../domain/usecase/agora/release_engine_usecase.dart';

import '../../../domain/usecase/group call/accept_group_call_usecase.dart';
import '../../../domain/usecase/group call/cancel_group_call_usecase.dart';
import '../../../domain/usecase/group call/create_group_call.dart';
import '../../../domain/usecase/group call/decline_group_call_usecase.dart';
import '../../states/group call/group_call_state.dart';
import '../../states/group call/paticipant_group_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
class GroupCallSessionVM extends StateNotifier<GroupCallState> with WidgetsBindingObserver {
  final CreateGroupCall createGroupCall;
  final GetAgoraTokenUseCase getAgoraTokenUseCase;
  final InitializeEngineUseCase initializeEngineUseCase;
  final JoinChannelUseCase joinChannelUseCase;
  final LeaveChannelUseCase leaveChannelUseCase;
  final ReleaseEngineUseCase releaseEngineUseCase;
  final RegisterEventHandlersUseCase registerEventHandlersUseCase;
  final AcceptGroupCallUseCase acceptGroupCallUseCase;
  final DeclineGroupCallUseCase declineGroupCallUseCase;
  final UpdateGroupCallUseCase updateGroupCallUseCase;
  final String currentUserUid;
  final String currentUserName;
  final String currentProfile;

  RtcEngine? engine;
  Timer? _callTimer;
  Timer? _networkMonitorTimer;
  GroupCallSessionVM({
    required this.createGroupCall,
    required this.getAgoraTokenUseCase,
    required this.initializeEngineUseCase,
    required this.joinChannelUseCase,
    required this.leaveChannelUseCase,
    required this.releaseEngineUseCase,
    required this.registerEventHandlersUseCase,
    required this.acceptGroupCallUseCase,
    required this.declineGroupCallUseCase,
    required this.updateGroupCallUseCase,
    required this.currentUserUid,
    required this.currentUserName,
    required this.currentProfile,
  }) : super( GroupCallState()) {

    WidgetsBinding.instance.addObserver(this);
     if(state.callStatus == CallStatus.ringing){
       startRinging();
    }  else if(state.callStatus == CallStatus.connected){
      startCallTimer();
    }


  }
  DateTime? _ringingStartTime;
  Timer? _ringingTimer;
  final NetworkMonitor _networkMonitor = NetworkMonitor();
  final ErrorHandler _errorHandler = ErrorHandler();
  final AgoraUtils _agoraUtils=AgoraUtils();
  int get localUid => _agoraUtils.getLocalUidSafe(currentUserUid);

  @override
  void dispose() {
    _callTimer?.cancel();
    releaseEngineUseCase.execute().catchError((_) {});
    WidgetsBinding.instance.removeObserver(this);
    _networkMonitor.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState stateLifecycle) async {
    if (state.activeCall == null) return;

    if (stateLifecycle == AppLifecycleState.paused) {
      if (state.isLocalPreviewVisible && state.isVideo) {
        await engine?.stopPreview();
      }
    } else if (stateLifecycle == AppLifecycleState.resumed) {
      if (state.isLocalPreviewVisible && state.isVideo) {
        await engine?.startPreview();
      }
    }
  }

  void updateCameraEffects(bool enabled) {
    state = state.copyWith(cameraEffectsEnabled: enabled);
  }
  void updateIpProtection(bool enabled) {
    state = state.copyWith(ipProtectionEnabled: enabled);
  }
  Future<void> toggleMute() async {

    state = state.copyWith(isMuted: !state.isMuted);
    if (engine == null) return;

    try{

     if (engine != null) await engine?.enableLocalAudio(!state.isMuted);

     final localUid = getAgoraUidFromFirebaseUid(currentUserUid);
     final updated = Map<int, ParticipantGroupState>.from(state.participants);
     if (updated.containsKey(localUid)) {
       updated[localUid] = updated[localUid]!.copyWith(isMutedLocally: state.isMuted);
       state = state.copyWith(participants: updated);
     }
   }catch(e){
      handleError(!state.isMuted ? "Muting microphone" : "Unmuting microphone", e);

    }
  }


  Future<void> toggleSpeaker() async {
    if (engine == null) return;
    state = state.copyWith(isSpeakerOn: !state.isSpeakerOn);
    try{
      await engine?.setEnableSpeakerphone(state.isSpeakerOn);
      final localUid = getAgoraUidFromFirebaseUid(currentUserUid);
      final updated = Map<int, ParticipantGroupState>.from(state.participants);
      if (updated.containsKey(localUid)) {
        updated[localUid] = updated[localUid]!.copyWith(isSpeakerLocally: state.isSpeakerOn);
        state = state.copyWith(participants: updated);
      }
    }catch(e){
      handleError( !state.isSpeakerOn ? "Enabling speaker" : "Disabling speaker", e);

    }
  }

  Future<void> toggleCamera() async {
    if (engine == null) return;
    state = state.copyWith(isCameraOn: !state.isCameraOn);
    try{

      await engine?.enableLocalVideo(state.isCameraOn);

      final localUid = getAgoraUidFromFirebaseUid(currentUserUid);
      final updated = Map<int, ParticipantGroupState>.from(state.participants);
      if (updated.containsKey(localUid)) {
        updated[localUid] = updated[localUid]!.copyWith(isVideoEnabled: state.isCameraOn);
        state = state.copyWith(participants: updated);
      }
    }catch(e){
      handleError( !state.isCameraOn? "Turning on camera" : "Turning off camera", e);

    }
  }

  Future<void> switchCamera() async {
    if (engine == null) return;

    try {
      if (!state.isLocalPreviewVisible) {
        await engine?.startPreview();
        state = state.copyWith(isLocalPreviewVisible: true);
      }

      await engine?.switchCamera();
      final localUid = getAgoraUidFromFirebaseUid(currentUserUid);
      final updated = Map<int, ParticipantGroupState>.from(state.participants);
      if (updated.containsKey(localUid)) {
        updated[localUid] = updated[localUid]!.copyWith(
            isFrontCamera: !updated[localUid]!.isFrontCamera
        );
        state = state.copyWith(participants: updated);
      }
    } catch (e) {
      handleError("Switching camera", e);
    }
  }



  Future<void> toggleLocalPreview() async {
    state = state.copyWith(isLocalPreviewVisible: !state.isLocalPreviewVisible);
    if (engine == null) return;
try{
  if (state.isLocalPreviewVisible)
    await engine?.startPreview();
  else await engine?.stopPreview();

}catch(e){
  state = state.copyWith(error: "Failed to toggle preview: $e");
  handleError("Toggling camera preview", e);
}


  }
  void startCallTimer() {
    _callTimer?.cancel();
    if (state.callStatus != CallGroupStatus.connected) return;

    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      state = state.copyWith(callDuration: state.callDuration + const Duration(seconds: 1));
    });
  }

  Timer? _ringingTextTimer;

  void startRinging() {
    _ringingStartTime = DateTime.now();
    state = state.copyWith(callStatus: CallGroupStatus.ringing);

    _ringingTimer?.cancel();
    _ringingTextTimer?.cancel();

    _ringingTimer = Timer.periodic(Duration(seconds: 1), (_) {
      if (state.callStatus != CallGroupStatus.ringing) {
        _ringingTimer?.cancel();
        _ringingTextTimer?.cancel();
        return;
      }

      final elapsed = DateTime.now().difference(_ringingStartTime!);
      final noOneAnswered = state.participants.values
          .where((p) => p.uid != _agoraUtils.getLocalUidSafe(currentUserUid))
          .isEmpty;

      if (elapsed >= Duration(minutes: 1) && noOneAnswered) {
        endCallForEveryone();
        _ringingTimer?.cancel();
        _ringingTextTimer?.cancel();
      }
    });

    _ringingTextTimer = Timer.periodic(Duration(seconds: 1), (_) {
      if (state.callStatus == CallGroupStatus.ringing) {
        state = state.copyWith(
          ringingTextCounter: (state.ringingTextCounter + 1) % 3,
        );
      } else {
        _ringingTextTimer?.cancel();
      }
    });
  }
  String get ringingText {
    final dots = (state.ringingTextCounter + 1);
    return 'Ringing${'.' * dots}';
  }


  Future<void> acceptGroupCall(String callId ,) async {
    if (!await _networkMonitor.checkInternet()) {
      state = state.copyWith(error: "check the Network connection");
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      await acceptGroupCallUseCase.execute(callId, currentUserUid,state.activeCall!.groupId);
      final entity = state.activeCall;
      if (entity == null) return;
      if (entity.acceptedMembers.length >= 8) {
        state = state.copyWith(error: "reach maximum 8 members ");
        return;
      }
      final localAgoraUid = getAgoraUidFromFirebaseUid(currentUserUid);

      final token = await getAgoraTokenUseCase.execute(channelId: callId, uid: localAgoraUid);
      await joinChannelUseCase.execute(token: token, channelId: callId, uid: localAgoraUid, isVideo:
      entity.isVideo);

      registerEventHandlersUseCase.execute(
        onUserJoined: (remoteUid) {
          final updated = Map<int, ParticipantGroupState>.from(state.participants);
          if (updated.length < 8) updated[remoteUid] = ParticipantGroupState(uid: remoteUid, displayName: "عضو $remoteUid", callerId: callId,
              hasAcceptedCall: 'accepted');
          state = state.copyWith(participants: updated, callStatus: CallGroupStatus.connected);
        },
        onUserOffline: (remoteUid) {
          final updated =
          Map<int, ParticipantGroupState>.from(state.participants);

          if (updated.containsKey(remoteUid)) {
            updated[remoteUid] =
                updated[remoteUid]!.copyWith(hasAcceptedCall: "left");
          }

          state = state.copyWith(
            participants: updated,
            callStatus: CallGroupStatus.ended,
          );
        },
        onJoinSuccess: (localUid) {
          final updated = Map<int, ParticipantGroupState>.from(state.participants);
          updated[localUid] = ParticipantGroupState(uid: localUid, displayName: currentUserName, photoUrl: currentProfile, callerId: callId,
              hasAcceptedCall: "accepted");
          state = state.copyWith(participants: updated, callStatus: CallGroupStatus.connected);
        }
        ,
        onError: (msg) => state = state.copyWith(error: msg),
      );
      final isVideo = toGroupCallEntity(state.activeCall!)?.isVideo ?? true;
      await engine?.enableVideo();
      await engine?.enableAudio();
      await engine?.startPreview();
      state = state.copyWith(
        token: token,
        callStatus: CallGroupStatus.connected,
        isVideo: isVideo,
        isLoading: false,
      );

      _startNetworkMonitorForCall();
    } catch (e) {
      handleError("Accepting call", e);
    }
  }


  Future<void> declineGroupCall(String callId) async {
    try {
      await declineGroupCallUseCase.execute(callId, currentUserUid,state.activeCall!.groupId);
     // state = state.copyWith(callStatus: CallGroupStatus.ended);
      state = state.copyWith(error:'You declined the call',activeCall: null,
      );


    } catch (e) {
      handleError("Decline call", e);
    }
  }
  Future<void> endCallForEveryone() async {
    try {
      _callTimer?.cancel();
      await updateGroupCallUseCase.execute(state.activeCall!.callId,'ended',state.activeCall!.groupId);
      await leaveChannelUseCase.execute();
      await releaseEngineUseCase.execute();
      state = state.copyWith(
        activeCall: null,
        token: null,
        participants: {},
        callDuration: Duration.zero,
        callStatus: CallGroupStatus.ended,
      );
    } catch (e) {
      handleError("End call for every one", e);
    }
  }

  Future<void> endCall() async {
    try {
      _callTimer?.cancel();

      final updatedParticipants = Map<int, ParticipantGroupState>.from(state.participants);
      final localUid = getAgoraUidFromFirebaseUid(currentUserUid);
      updatedParticipants.remove(localUid);

      await leaveChannelUseCase.execute();
      await releaseEngineUseCase.execute();

      state = state.copyWith(
        participants: updatedParticipants,
        callDuration: Duration.zero,
          callStatus: CallGroupStatus.ended
      );

    } catch (e) {
      handleError("End call", e);
    }
  }

  List<ParticipantGroupState?> get screenSlots {
    final slots = List<ParticipantGroupState?>.filled(8, null);
    int i = 0;
    state.participants.forEach((_, participant) {
      if (i < 8) {
        slots[i] = participant ;
        i++;
      }
    });
    return slots;
  }

  Future<void> cancelGroupCall(String callId) async {
    try {
      await updateGroupCallUseCase.execute(callId,'cancelled',state.activeCall!.groupId);
      await endCall();
      state = state.copyWith(callStatus: CallGroupStatus.ended);
    } catch (e) {
      handleError("Cancelling call", e);
    }
  }
  GroupCallEntity? toGroupCallEntity(CallEntity entity) {
    return entity is GroupCallEntity ? entity : null;
  }

  void _startNetworkMonitorForCall() {
    _networkMonitorTimer?.cancel();
    _networkMonitorTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      final connected = await _networkMonitor.checkInternet();
      final updated = Map<int, ParticipantGroupState>.from(state.participants);
      final localUid = getAgoraUidFromFirebaseUid(currentUserUid);
      if (!connected) {
        if (currentUserUid == state.activeCall?.membersUid.first) {
          endCallForEveryone();
        } else {
          if (updated.containsKey(localUid)) {
            updated[localUid] = updated[localUid]!.copyWith(isVideoEnabled: false);
          }
          state = state.copyWith(participants: updated, error: "Check internet connection.");
        }
      } else {
        if (updated.containsKey(localUid)) {
          updated[localUid] = updated[localUid]!.copyWith(isVideoEnabled: true);
        }
        if (connected && state.callStatus != CallGroupStatus.connected) {
          state = state.copyWith(callStatus: CallGroupStatus.connected);
        }

        if (state.error == "Internet connection interrupted") state = state.copyWith(error: null);
        state = state.copyWith(participants: updated);

      }
    });
  }
  String formatDurationForUI(Duration duration) {
    return DateTimeUtils.formatDuration(duration);
  }
  void handleError(String actionDescription, dynamic error) {
    final message = _errorHandler.buildMessage(actionDescription, error);
    state = state.copyWith(error: message);
  }
}
