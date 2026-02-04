import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/config/agora_config.dart';
import '../../../core/utils/agora_uid_mapp.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/utils/network_monitor.dart';
import '../../../domain/entites/call entities/call_entity.dart';
import '../../../domain/entites/singel call/single_call_entity.dart';
import '../../../domain/usecase/agora/get_agora_token_ussecase.dart';
import '../../../domain/usecase/agora/initialize_engine_usecase.dart';
import '../../../domain/usecase/agora/join_channel_usecase.dart';
import '../../../domain/usecase/agora/leave_channel_usecase.dart';
import '../../../domain/usecase/agora/register_eventhandel_usecase.dart';
import '../../../domain/usecase/agora/release_engine_usecase.dart';
import '../../../domain/usecase/singel call/accept_call_usecase.dart';
import '../../../domain/usecase/singel call/cancel_call_usecase.dart';
import '../../../domain/usecase/singel call/create_single_call.dart';
import '../../../domain/usecase/singel call/decline_call_usecase.dart';
import '../../states/singel call/participant_single_state.dart';
import '../../states/singel call/singel_call_state.dart';
class SingleCallVM extends StateNotifier<SingelCallSessionState> with WidgetsBindingObserver {
  final GetAgoraTokenUseCase getAgoraTokenUseCase;
  final JoinChannelUseCase joinChannelUseCase;
  final LeaveChannelUseCase leaveChannelUseCase;
  final ReleaseEngineUseCase releaseEngineUseCase;
  final RegisterEventHandlersUseCase registerEventHandlersUseCase;
  final AcceptCallUseCase acceptCallUseCase;
  final DeclineCallUseCase declineCallUseCase;
  final CancelCallUseCase cancelCallUseCase;
  final String currentUserUid;
  final String currentUserName;
  final String currentProfile;
  RtcEngine? engine;
  Timer? _callTimer;
  Duration elapsed = Duration.zero;

  SingleCallVM({
    required this.getAgoraTokenUseCase,
    required this.joinChannelUseCase,
    required this.leaveChannelUseCase,
    required this.releaseEngineUseCase,
    required this.registerEventHandlersUseCase,
    required this.acceptCallUseCase,
    required this.declineCallUseCase,
    required this.cancelCallUseCase,
    required this.currentUserUid,
    required this.currentUserName,
    required this.currentProfile,
  }) : super(const SingelCallSessionState()) {
    if(state.callSingleStatus == CallSingleStatus.ringing){
      startRingingTimer();
    }
    else if(state.callSingleStatus == CallSingleStatus.connected){
      startCallDuration();
    }
    else  if(state.callSingleStatus == CallSingleStatus.ended){
      endCall();
    }
    WidgetsBinding.instance.addObserver(this);
  }
  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _callTimer?.cancel();
    _callDurationTimer?.cancel();
    _networkMonitor.stop();
    releaseEngineUseCase.execute().catchError((_) {});
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  final NetworkMonitor _networkMonitor = NetworkMonitor();
  final ErrorHandler _errorHandler = ErrorHandler();

  @override
  void didChangeAppLifecycleState(AppLifecycleState stateLifecycle) async {
    if (state.activeCall == null) return;
    if (stateLifecycle == AppLifecycleState.paused && state.isLocalPreviewVisible && state.isVideo) {
      await stopLocalPreview();
    } else if (stateLifecycle == AppLifecycleState.resumed && state.isLocalPreviewVisible && state.isVideo) {
      await startLocalPreviewIfVideo();
    }
  }





  ParticipantState get localParticipant {
    final singleCall = toSingleCallEntity(state.activeCall);
    return state.participants.values.firstWhere(
          (p) => p.displayName == singleCall?.callerName,
      orElse: () => ParticipantState(uid: 0, displayName: 'You'),
    );
  }

  ParticipantState get remoteParticipant {
    final local = localParticipant;
    return state.participants.values.firstWhere(
          (p) => p.displayName != local.displayName,
      orElse: () => ParticipantState(uid: 0, displayName: '', photoUrl: ''),
    );
  }
  Timer? _timeoutTimer;
  Timer? _callDurationTimer;

  void startCallDuration() {
    _callDurationTimer?.cancel();
    _callDurationTimer = Timer.periodic(Duration(seconds: 1), (_) {
      state = state.copyWith(callDuration: state.callDuration + Duration(seconds: 1));
    });
  }

  void startRingingTimer() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(Duration(minutes:1), () {
      if (state.callSingleStatus == CallSingleStatus.ringing) {
        endCall();
        state = state.copyWith(callSingleStatus: CallSingleStatus.ended);

      }
    });
  }


  Future<void> acceptCall(  String callId,String receiverId,
      ) async {

    try{
      await acceptCallUseCase.execute(callId,currentUserUid,receiverId,);
      final entity = state.activeCall;
      if (entity == null) return;

      final token = await getAgoraTokenUseCase.execute(
        channelId: callId,
        uid: getAgoraUidFromFirebaseUid(currentUserUid),
      );

      await joinChannelUseCase.execute(
        token: token,
        channelId: callId,
        uid: getAgoraUidFromFirebaseUid(currentUserUid),
        isVideo: entity.isVideo,
      );

      if (entity.isVideo) {
        await engine?.enableVideo();
        await engine?.startPreview();
        state = state.copyWith(
          isLocalPreviewVisible: true,
          isCameraOn: true,
        );
      } else {
        await engine?.enableAudio();
      }

      state = state.copyWith(callSingleStatus: CallSingleStatus.connected,
          error: 'you are accept the call');
      _startNetworkMonitorForSingleCall();
    }catch(e){
      handleError("Accepting call", e);
    }
  }
  Future<void> declineCall(
  String callId,
      String receiverId,
      ) async {

    try{

      await declineCallUseCase.execute( state.activeCall!.callId, currentUserUid,receiverId,
          );
      await endCall();
      state = state.copyWith(error:'You declined the call',);

    }catch(e){
      handleError("Declining call", e);
    }
  }
  Future<void> cancelCall( String callId,String receiverId) async {


    try {
      print("CancelCall: leaving channel...");

      await leaveChannelUseCase.execute();
      await releaseEngineUseCase.execute();

      await cancelCallUseCase.execute(callId, currentUserUid, receiverId);
      print("CancelCall: Firestore updated successfully");

      state = state.copyWith(
        activeCall: null,
        token: null,
        participants: {},
        callDuration: Duration.zero,
        callSingleStatus: CallSingleStatus.ended,
      );
    } catch (e) {
      print("CancelCall Error: $e");
      handleError("Cancelling call", e);
    }
  }




  Future<void> endCall() async {
    try {
      await leaveChannelUseCase.execute();
      await releaseEngineUseCase.execute();
      state = state.copyWith(activeCall: null, token: null, participants: {},
          callDuration: Duration.zero, callSingleStatus: CallSingleStatus
              .ended);
    } catch (e) {
      handleError(" End Calling", e);
    }
  }

  void updateCameraEffects(bool enabled) {
    state = state.copyWith(cameraEffectsEnabled: enabled);
  }

  void updateIpProtection(bool enabled) {
    state = state.copyWith(ipProtectionEnabled: enabled);
  }
  Future<void> toggleMute() async {
    if (engine == null) {
      state = state.copyWith(error: "Audio engine not initialized.");
      return;
    }

    final newMuteState = !state.isMuted;
    state = state.copyWith(isMuted: newMuteState);

    try {
      await engine?.enableLocalAudio(!newMuteState);
    } catch (e) {
      handleError(newMuteState ? "Muting microphone" : "Unmuting microphone", e);

    }
  }

  Future<void> toggleSpeaker() async {
    if (engine == null) {
      state = state.copyWith(error: "Audio engine not initialized.");
      return;
    }
    final newSpeakerState = !state.isSpeakerOn;
    state = state.copyWith(isSpeakerOn: newSpeakerState);

    try {
      await engine?.setEnableSpeakerphone(newSpeakerState);
    } catch (e) {
      handleError(newSpeakerState ? "Enabling speaker" : "Disabling speaker", e);
    }
  }


  Future<void> startLocalPreviewIfVideo() async {
    if (state.isVideo && engine != null) {
      try {
        await engine?.startPreview();
        state = state.copyWith(isLocalPreviewVisible: true);
      } catch (e) {
        handleError("Starting camera preview", e);
      }
    }
  }

  Future<void> stopLocalPreview() async {
    if (engine == null) {
      state = state.copyWith(error: "Local video engine not initialized.");
      return;
    }
    try {
      await engine?.stopPreview();
      state = state.copyWith(isLocalPreviewVisible: false);
    } catch (e) {
      handleError("Stopping camera preview", e);
    }
  }
  Future<void> switchCamera() async {
    if (engine == null) {
      state = state.copyWith(error: "Local video engine not initialized.");
      return;
    }
    try {
      await engine?.switchCamera();
    } catch (e) {
      handleError("Switching camera", e);
    }
  }


  Future<void> toggleCamera() async {
    if (engine == null) {
      state = state.copyWith(error: "Local video engine not initialized.");
      return;
    }
    final newCameraState = !state.isCameraOn;
    state = state.copyWith(isCameraOn: newCameraState);

    try {
      await engine?.enableLocalVideo(newCameraState);
    } catch (e) {
      handleError(newCameraState ? "Turning on camera" : "Turning off camera", e);

    }
  }


  Future<void> toggleLocalPreview() async {
    final newVisibility = !state.isLocalPreviewVisible;
    state = state.copyWith(isLocalPreviewVisible: newVisibility);

    if (engine == null) return;

    try {
      if (newVisibility) {
        await engine?.startPreview();
      } else {
        await engine?.stopPreview();
      }
    } catch (e, stackTrace) {
      state = state.copyWith(error: "Failed to toggle preview: $e");
      handleError("Toggling camera preview", e);
    }
  }
  String get ringingText {
    final dots = (DateTime.now().second % 3) + 1;
    return 'Ringing${'.' * dots}';
  }
  SingleCallEntity? toSingleCallEntity(CallEntity? entity) {
    if (entity == null) return null;
    return entity is SingleCallEntity ? entity : null;
  }
  void _startNetworkMonitorForSingleCall() {
    final localUid = getAgoraUidFromFirebaseUid(currentUserUid);

    _networkMonitor.start(
      interval: const Duration(seconds: 3),

      onCheck: (connected) async {
        final updated = Map<int, ParticipantState>.from(state.participants);

        if (!connected) {
          if (updated.containsKey(localUid)) {
            updated[localUid] =
                updated[localUid]!.copyWith(isVideoEnabled: false);
          }

          state = state.copyWith(
            participants: updated,
            error: "Internet connection interrupted",
          );
        } else {
          if (updated.containsKey(localUid)) {
            updated[localUid] =
                updated[localUid]!.copyWith(isVideoEnabled: true);
          }

          if (state.error == "Internet connection interrupted") {
            state = state.copyWith(error: null);
          }

          state = state.copyWith(participants: updated);
        }
      },
    );
  }
  void handleError(String actionDescription, dynamic error) {
    final message = _errorHandler.buildMessage(actionDescription, error);
    state = state.copyWith(error: message);
  }

  String formatDurationForUI(Duration duration) {
    return DateTimeUtils.formatDuration(duration);
  }

}





