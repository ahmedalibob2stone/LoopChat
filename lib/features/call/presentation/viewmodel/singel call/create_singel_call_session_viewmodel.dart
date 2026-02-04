  import 'dart:async';
  import 'package:agora_rtc_engine/agora_rtc_engine.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import 'package:permission_handler/permission_handler.dart';
  import '../../../../../core/config/agora_config.dart';
import '../../../../profile/domain/usecase/blocking/is_blocked_users_usecase.dart';
import '../../../core/utils/agora_uid_mapp.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/utils/network_monitor.dart';
  import '../../../domain/entites/singel call/single_call_entity.dart';
  import '../../../domain/usecase/agora/initialize_engine_usecase.dart';
  import '../../../domain/usecase/agora/join_channel_usecase.dart';
  import '../../../domain/usecase/agora/register_eventhandel_usecase.dart';
  import '../../../domain/usecase/singel call/create_single_call.dart';
  import '../../states/singel call/participant_single_state.dart';
  import '../../states/singel call/singel_call_state.dart';
  class CreateSingelCallSessionViewmodel extends StateNotifier<SingelCallSessionState> {
    final CreateSingleCall createSingleCall;
    final InitializeEngineUseCase initializeEngineUseCase;
    final JoinChannelUseCase joinChannelUseCase;
    final RegisterEventHandlersUseCase registerEventHandlersUseCase;
    final IsBlockedUsersUseCase isBlockedUsersUseCase;

    final String currentUserUid;
    final String currentUserName;
    final String currentProfile;

    RtcEngine? engine;

    CreateSingelCallSessionViewmodel({
      required this.createSingleCall,
      required this.initializeEngineUseCase,
      required this.joinChannelUseCase,
      required this.registerEventHandlersUseCase,
      required this.isBlockedUsersUseCase,
      required this.currentUserUid,
      required this.currentUserName,
      required this.currentProfile,
    }) : super(const SingelCallSessionState()) {

    }
    final NetworkMonitor _networkMonitor = NetworkMonitor();
    final ErrorHandler _errorHandler = ErrorHandler();

    @override
    void dispose() {
      _networkMonitor.stop();
      super.dispose();
    }
    Future<void> startSingleCall({
      required String receiverId,
      required bool isVideo,
      required String receiverName,
      required String receiverProfile,
    }) async {
      if (!await _networkMonitor.checkInternet()) {
        state = state.copyWith(error: "No internet connection.");
        return;
      }
      final blockedResult = await isBlockedUsersUseCase.isBlocked(
        otherUserId: receiverId,
      );

      final iBlocked = blockedResult['iBlocked'] ?? false;
      final heBlocked = blockedResult['heBlocked'] ?? false;

      if (iBlocked) {
        state = state.copyWith(error: "You cannot start a call because you have blocked this user."
        );
        return;
      }

      if (heBlocked) {
        state = state.copyWith(error: "You cannot start a call because this user has blocked you."
        );
        return;
      }

      final int localAgoraUid = getAgoraUidFromFirebaseUid(currentUserUid);
      state = state.copyWith(
        isLoading: true,
        isVideo: isVideo,
        error: null,
        callSingleStatus: CallSingleStatus.ringing,
        participants: {
          localAgoraUid: ParticipantState(
            uid: localAgoraUid,
            displayName: currentUserName,
            photoUrl: currentProfile,
            isVideoEnabled: isVideo,

          ),

        },
          localAgoraUid:localAgoraUid
      );

      final permissions = isVideo ? [Permission.microphone, Permission.camera] : [Permission.microphone];
      final statuses = await permissions.request();
      for (var status in statuses.values) {
        if (!status.isGranted) {
          state = state.copyWith(error: "Required permissions are denied.", isLoading: false);
          return;
        }
      }

      try {
        engine = await initializeEngineUseCase.execute(appId: AgoraConfig.appId);
        if (isVideo) {
          await engine!.enableVideo();
          await engine!.startPreview();
          state = state.copyWith(
            isLocalPreviewVisible: true,
            isCameraOn: true,

          );
        } else {
          await engine!.enableAudio();
        }
        final result = await createSingleCall.execute(
          isVideo: isVideo,
          callerId: currentUserUid,
          callerName: currentUserName,
          callerPic: currentProfile,
          receiverId: receiverId,
          receiverName: receiverName,
          receiverPic: receiverProfile,
          currentUserUid: currentUserUid,
        );
           final callId = result['callId'];
        final token = result['token'];
        final localAgoraUid = result['localAgoraUid'];
        state = state.copyWith(
          activeCall: SingleCallEntity(
            hasDialled: true,
            timestamp: DateTime.now(),
            isVideo: isVideo,
            callerName: currentUserName,
            callerPic: currentProfile,
            receiverId: receiverId,
            receiverName: receiverName,
            receiverPic: receiverProfile,
            callId: callId,
            callerId: currentUserUid,
          ),
        );
        state = state.copyWith(callSingleStatus: CallSingleStatus.ringing);

        await joinChannelUseCase.execute(
          token: token,
          channelId: callId,
          uid: localAgoraUid,
          isVideo: isVideo,
        );
        registerEventHandlersUseCase.execute(
          onUserJoined: (remoteUid) {
            final updatedParticipants = Map<int, ParticipantState>.from(state.participants);
            updatedParticipants[remoteUid] = ParticipantState(
              uid: remoteUid,
              displayName: receiverName,
              photoUrl: receiverProfile,
              isVideoEnabled: isVideo,
            );
            state = state.copyWith(participants: updatedParticipants, callSingleStatus: CallSingleStatus.connected);
          },
          onUserOffline: (remoteUid) {
            state = state.copyWith(participants: {}, activeCall: null, callSingleStatus: CallSingleStatus.ended);
          },
          onJoinSuccess: (localUid) {
            final updatedParticipants = Map<int, ParticipantState>.from(state.participants);
            updatedParticipants[localUid] = ParticipantState(
              uid: localUid,
              displayName: currentUserName,
              photoUrl: currentProfile,
              isVideoEnabled: isVideo,
            );
            state = state.copyWith(participants: updatedParticipants,
            );
          },
          onError: (msg) {
            state = state.copyWith(error: msg, callSingleStatus: CallSingleStatus.ended);
          },
        );



        _startNetworkMonitorForSingleCall();
      } catch (e) {
        handleError("Starting call", e);

      }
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
    Future<void> switchCamera() async {
      if (engine == null) {
        state = state.copyWith(error: "Local video engine not initialized.");
        return;
      }
      try {
        await engine!.switchCamera();
      } catch (e) {
        handleError("Switching camera", e);
      }
    }
  }





