import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../provider/group call/viewmodel/group_call_session_viewmodel_provider.dart';
import '../../../states/group call/group_call_state.dart';
import '../../widgets/big_action_buttom_widget.dart';
import '../../widgets/small_call_button_widget.dart';

class GroupActiveCallScreen extends ConsumerStatefulWidget {
  final String callId;
  const GroupActiveCallScreen({Key? key, required this.callId}) : super(key: key);

  @override
  ConsumerState<GroupActiveCallScreen> createState() => _GroupActiveCallScreenState();
}

class _GroupActiveCallScreenState extends ConsumerState<GroupActiveCallScreen> {
  Duration elapsed = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.read(groupCallVMProvider.notifier);
    final state = ref.watch(groupCallVMProvider);
    final localUid = vm.localUid;
    final participants = state.participants.values.toList();
    ref.listen<GroupCallState>(groupCallVMProvider, (prev, next) {
      if (next.error != null &&
          next.error!.isNotEmpty &&
          next.error != prev?.error) {
        AppSnackbar.showError(context, next.error!);
      }
    });


    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(top: 70.0, bottom: 140.0),
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 9 / 16,
                  ),
                  itemCount: participants.length,
                  itemBuilder: (context, index) {
                    final p = participants[index];
                    if (p == null) {
                      return Container(color: Colors.black);
                    }

                    if (p.hasAcceptedCall == "declined") {
                      return Center(
                        child: Text(
                          "${p.displayName} declined the call",
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      );
                    }

                    if (p.hasAcceptedCall == "") {
                      return Center(
                        child: Text(
                          "Ringing...",
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      );
                    }
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (p.hasAcceptedCall == "accepted" && vm.engine != null)
                          AgoraVideoView(
                            controller: p.uid == localUid
                                ? VideoViewController(
                              rtcEngine: vm.engine!,
                              canvas: VideoCanvas(uid: localUid),
                            )
                                : VideoViewController.remote(
                              rtcEngine: vm.engine!,
                              canvas: VideoCanvas(uid: p.uid),
                              connection: RtcConnection(channelId: widget.callId),
                            ),
                          ),

                        if (p.uid == localUid)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                              icon: Icon(Icons.switch_camera, color: Colors.white70),
                              onPressed: () => vm.switchCamera(),
                            ),
                          ),

                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              p.displayName,
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ),
                        ),

                        if (p.isMutedLocally)
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Icon(Icons.mic_off, color: Colors.white70, size: 18),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),

            Positioned(
              top: 18,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  state.callStatus == CallGroupStatus.connected
                      ? vm.formatDurationForUI(state.callDuration)
                      : 'Connecting...',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),

            Positioned(
              bottom: 28,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SmallCallButton(
                    onTap: () => vm.toggleMute(),
                    icon: state.isMuted ? Icons.mic_off : Icons.mic,
                    label: 'Mute',
                  ),
                  BigActionButton(
                    onTap: () async {
                      final isCaller = state.activeCall != null &&
                          vm.currentUserUid == state.activeCall!.callId;

                      if (isCaller) {
                        await vm.endCallForEveryone();
                        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
                      } else {
                        await vm.endCall();
                        if (mounted) Navigator.of(context).pop();
                      }
                    },
                    icon: Icons.call_end, colors:Colors.red,
                  ),
                  SmallCallButton(
                    onTap: () => vm.toggleSpeaker(),
                    icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                    label: 'Speaker',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
