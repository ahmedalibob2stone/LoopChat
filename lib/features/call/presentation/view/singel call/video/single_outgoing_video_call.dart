import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/agora_uid_mapp.dart';
import '../../../provider/singel call/viewmodel/create_singel_call_session_viewmodel.dart';
import '../../../provider/singel call/viewmodel/singel_call_session_viewmodel_provider.dart';
import '../../../states/singel call/singel_call_state.dart';
import '../../widgets/big_action_buttom_widget.dart';

class OutgoingCallScreen extends ConsumerStatefulWidget {
  final String receiverName;
  final String receiverPic;
  final bool isVideo;
  final String receiverId;

  const OutgoingCallScreen({
    Key? key,
    required this.receiverName,
    required this.receiverPic,
    required this.isVideo,
    required this.receiverId,

  }) : super(key: key);

  @override
  ConsumerState<OutgoingCallScreen> createState() => _OutgoingCallScreenState();
}

class _OutgoingCallScreenState extends ConsumerState<OutgoingCallScreen> {
  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.read(singleCallVMProvider.notifier);
    final state = ref.watch(singleCallVMProvider);
    final createVm = ref.read(CraeteSingleCallVMProvider.notifier);
    final isConnected = state.callSingleStatus == CallSingleStatus.connected;


    final canRenderRemoteVideo = vm.engine != null && state.activeCall != null;
    final canRenderLocalPreview = vm.engine != null &&
        state.localAgoraUid != null &&
        state.isLocalPreviewVisible;

    ref.listen<SingelCallSessionState>(
      singleCallVMProvider,
          (prev, next) {
        if (next.error != null && next.error!.isNotEmpty) {
          AppSnackbar.showError(context, next.error!);
        }
      },
    );

    if ( !canRenderLocalPreview) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: widget.receiverPic.isEmpty
                    ? Container(color: Colors.black)
                    :CachedNetworkImage(
                  imageUrl:  widget.receiverPic,
                  fit: BoxFit.cover,
                ),
              ),

                Positioned(
                left: 16,
                bottom: 120,
                child: SizedBox(
                  width: 120,
                  height: 160,
                  child:Container(
                    width: 120,
                    height: 160,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[900],
                    ),
                    child: Center(
                      child: Text('Camera Off',
                          style: TextStyle(color: Colors.white)),
                    ),
                  )
                ),
              ),
              Positioned(
                top: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: isConnected
                      ? Text(
                    vm.formatDurationForUI(state.callDuration)
                    ,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: Colors.white),
                  )
                      : Text(
                    state.callSingleStatus == CallSingleStatus.ringing
                        ? vm.ringingText
                        : 'ringing..',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 30,
                right: 16,
                child: IconButton(
                  onPressed: () async {
                    await vm.switchCamera();
                  },
                  icon: Icon(Icons.switch_camera, color: Colors.white),
                ),
              ),
              Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CallControlButton(
                      icon: state.isMuted ? Icons.mic_off : Icons.mic,
                      label: state.isMuted ? 'Muted' : 'Mute',
                      onTap: () async {
                        await vm.toggleMute();
                      },
                    ),
                    BigActionButton(
                      onTap: () async {
                        await vm.cancelCall(state.activeCall!.callId??'',widget.receiverId);
                        if (mounted) Navigator.of(context).pop();
                      },
                      icon: Icons.call_end, colors:Colors.red,
                    ),
                    _CallControlButton(
                      icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                      label: 'Speaker',
                      onTap: () async {
                        await vm.toggleSpeaker();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              if (canRenderRemoteVideo)
                Positioned.fill(
                  child: AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine: vm.engine!,
                      canvas: VideoCanvas(
                          uid: getAgoraUidFromFirebaseUid(widget.receiverId)),
                      connection:
                      RtcConnection(channelId: state.activeCall?.callId ?? ''),
                    ),
                  ),
                ),
              Positioned(
                left: 16,
                bottom: 120,
                child: canRenderLocalPreview
                    ? SizedBox(
                  width: 120,
                  height: 160,
                  child: AgoraVideoView(
                    controller: VideoViewController(
                      rtcEngine: vm.engine!,
                      canvas: VideoCanvas(uid: state.localAgoraUid),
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
                    child: Text('Camera Off',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
              Positioned(
                top: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    state.callSingleStatus == CallSingleStatus.ringing
                        ? vm.ringingText
                        : vm.formatDurationForUI(state.callDuration),
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
              Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CallControlButton(
                      icon: state.isMuted ? Icons.mic_off : Icons.mic,
                      label: state.isMuted ? 'Muted' : 'Mute',
                      onTap: () async {
                        await vm.toggleMute();
                      },
                    ),
                    BigActionButton(
                      onTap: () async {
                        if (state.activeCall != null) {
                          await vm.cancelCall(state.activeCall!.callId??'',widget.receiverId);
                        }
                        if (mounted) Navigator.of(context).pop();
                      },
                      icon: Icons.call_end, colors:Colors.red,
                    ),
                    _CallControlButton(
                      icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                      label: 'Speaker',
                      onTap: () async {
                        await vm.toggleSpeaker();
                      },
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 30,
                right: 16,
                child: IconButton(
                  onPressed: () async {
                    await vm.switchCamera();
                  },
                  icon: Icon(Icons.switch_camera, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _CallControlButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            radius: 26,
            backgroundColor: Colors.black54,
            child: Icon(icon, color: Colors.white),
          ),
        ),
        SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
