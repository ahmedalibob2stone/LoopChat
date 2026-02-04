

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../../core/utils/agora_uid_mapp.dart';
import '../../../provider/singel call/viewmodel/singel_call_session_viewmodel_provider.dart';
import '../../../states/singel call/singel_call_state.dart';
import '../../widgets/big_action_buttom_widget.dart';
import '../../widgets/control_button_widget.dart';

class ActiveVideoCallScreen extends ConsumerStatefulWidget {
  final String callId;
  final bool isVideo;
  final String receiverId;
  const ActiveVideoCallScreen({Key? key, required this.callId, this.isVideo = true, required this.receiverId}) : super(key: key);

  @override
  ConsumerState<ActiveVideoCallScreen> createState() => _ActiveVideoCallScreenState();
}

class _ActiveVideoCallScreenState extends ConsumerState<ActiveVideoCallScreen> {


  @override
  void initState() {
    super.initState();


  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.read(singleCallVMProvider.notifier);
    final state = ref.watch(singleCallVMProvider);
    ref.listen<SingelCallSessionState>(singleCallVMProvider,
            (prev, next) {
          if (next.error != null && next.error!.isNotEmpty ) {
            AppSnackbar.showError(context, next.error!);}
        }
    );
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: AgoraVideoView(
                controller: VideoViewController.remote(
                  rtcEngine: vm.engine!,
                  canvas: VideoCanvas(uid: getAgoraUidFromFirebaseUid(widget.receiverId)),
                  connection: RtcConnection(channelId: widget.callId),
                ),
              ),
            ),

            Positioned(
              top: 20,
              left: 16,
              child: state.isLocalPreviewVisible
                  ? SizedBox(
                width: 120,
                height: 160,
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: vm.engine!,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                ),
              )
                  : Container(
                width: 120,
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[900],
                ),
                child: Center(
                  child: Text('Camera Off', style: TextStyle(color: Colors.white)),
                ),
              ),
            )
            ,
            Positioned(
              top: 30,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  state.callSingleStatus == CallSingleStatus.connected ?
    vm.formatDurationForUI(state.callDuration)
                      : 'Connecting...',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            Positioned(
              top: 30,
              right: 16,
              child: IconButton(
                onPressed: () async => await vm.switchCamera(),
                icon: Icon(Icons.switch_camera, color: Colors.white),
              ),
            ),

            // bottom controls
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ControlButton(icon: state.isMuted ? Icons.mic_off : Icons.mic, label: 'Mute', onTap: () => vm.toggleMute()),
                  BigActionButton(

                    onTap: () async {
                      if (state.activeCall != null) {
                        await vm.cancelCall(state.activeCall!.callId??'',widget.receiverId);
                      }

                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }, icon: Icons.call_end, colors:Colors.red,

                  ),
                  ControlButton(icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off, label: 'Speaker', onTap: () => vm.toggleSpeaker()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
