import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';


import '../../../../../core/config/agora_config.dart';
import '../../../core/utils/network_monitor.dart';
import '../../../domain/entites/group call/group_call_entity.dart';
import '../../../domain/usecase/agora/initialize_engine_usecase.dart';
import '../../../domain/usecase/agora/join_channel_usecase.dart';
import '../../../domain/usecase/agora/register_eventhandel_usecase.dart';
import '../../../domain/usecase/group call/create_group_call.dart';
import '../../states/group call/group_call_state.dart';
import '../../states/group call/paticipant_group_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
class CreateGroupCallSessionViewmodel extends StateNotifier<GroupCallState> {
  final CreateGroupCall createGroupCall;
  final InitializeEngineUseCase initializeEngineUseCase;
  final JoinChannelUseCase joinChannelUseCase;
  final RegisterEventHandlersUseCase registerEventHandlersUseCase;
  final String currentUserUid;
  final String currentUserName;
  final String currentProfile;
  RtcEngine? engine;
  CreateGroupCallSessionViewmodel({
    required this.createGroupCall,
    required this.initializeEngineUseCase,
    required this.joinChannelUseCase,
    required this.registerEventHandlersUseCase,
    required this.currentUserUid,
    required this.currentUserName,
    required this.currentProfile,
  }) : super( GroupCallState()) {
  }
  @override
  void dispose() {
    _networkMonitor.stop();
    super.dispose();}

  final NetworkMonitor _networkMonitor = NetworkMonitor();

  Future<void> startGroupCall({
    required String groupId,
    required String groupName,
    required List<String> membersUid,
    required bool isVideo,
    required String groupPic,
  }) async {
    if (!await _networkMonitor.checkInternet()) {
      state = state.copyWith(error: "No internet connection.");
      return;
    }
    state = state.copyWith(isLoading: true, isVideo: isVideo, error: null,
      callStatus: CallGroupStatus.ringing,);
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

      final result=await createGroupCall.execute(
          isVideo: isVideo, groupId: groupId,
          groupName: groupName, membersUid: membersUid, acceptedMembers: [], declinedMembers: [],
          currentUserUid: currentUserUid, groupPic: groupPic);


      final callId =result['callId'];
      final token = result['token'];
      final localAgoraUid = result['localAgoraUid'];

      final participants = <int, ParticipantGroupState>{};
      participants[localAgoraUid] = ParticipantGroupState(
        uid: localAgoraUid,
        displayName: currentUserName,
        photoUrl: currentProfile, callerId:callId,
        hasAcceptedCall: "accepted",
      );

      state = state.copyWith(
          activeCall: GroupCallEntity(
            callId: callId,
            hasDialled: true,
            timestamp: DateTime.now(),
            isVideo: isVideo,
            groupId: groupId,
            groupName: groupName,
            membersUid: membersUid, acceptedMembers: [], declinedMembers: [], callerId: currentUserUid, groupPic: groupPic,
          ),
          participants:participants
      );

      state = state.copyWith(callStatus: CallGroupStatus.ringing);
      //   startRinging();
      await joinChannelUseCase.execute(token: token, channelId: callId, uid: localAgoraUid,
          isVideo: isVideo);

      registerEventHandlersUseCase.execute(
        onUserJoined: (remoteUid) {
          final updated = Map<int, ParticipantGroupState>.from(state.participants);
          if (updated.length < 8) {
            updated[remoteUid] = ParticipantGroupState(
                uid: remoteUid, displayName: "Participant $remoteUid", callerId:callId,
                hasAcceptedCall: 'accepted'

            );
            state = state.copyWith(participants: updated);
          } else {
            state = state.copyWith(error: "Maximum participants: 8");
          }
          state = state.copyWith(participants: updated, callStatus: CallGroupStatus.connected);

        },
        onUserOffline: (remoteUid) {
          final updated = Map<int, ParticipantGroupState>.from(state.participants);

          if (updated.containsKey(remoteUid)) {
            updated[remoteUid] = updated[remoteUid]!.copyWith(
              hasAcceptedCall: "left",
            );
          }

          state = state.copyWith(
            participants: updated,
            callStatus: CallGroupStatus.ended,
          );
        },

        onJoinSuccess: (localUid) {
          final updated = Map<int, ParticipantGroupState>.from(state.participants);

          if (updated.containsKey(localUid)) {
            updated[localUid] = updated[localUid]!.copyWith(
              hasAcceptedCall: "accepted",
            );
          }

          state = state.copyWith(
            participants: updated,
            callStatus: CallGroupStatus.connected,
          );
        },
        onError: (msg) => state = state.copyWith(error: msg),
      );

      await engine?.enableVideo();
      await engine?.enableAudio();
      await engine?.startPreview();
    } catch (e) {
      handleError("Starting call", e);
    }
  }



  void handleError(String actionDescription, dynamic error) {
    final message = "$actionDescription failed. ${_mapExceptionToMessage(error)}";
    state = state.copyWith(error: message);
  }

  String _mapExceptionToMessage(dynamic e) {
    if (e is TimeoutException) return "Connection timeout. Please try again.";
    if (e.toString().contains("SocketException") || e.toString().contains("network")) {
      return "No internet connection.";
    }
    if (e is FirebaseException) return e.message ?? "A Firebase error occurred.";
    return "An unexpected error occurred. Please try again.";
  }
}
