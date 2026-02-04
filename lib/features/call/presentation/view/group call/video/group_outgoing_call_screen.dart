import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../provider/group call/viewmodel/group_call_session_viewmodel_provider.dart';
import '../../../states/group call/group_call_state.dart';
import '../../widgets/big_action_buttom_widget.dart';
import '../../widgets/small_call_button_widget.dart';
import 'group_active_call_screan.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

class GroupOutgoingCallScreen extends ConsumerStatefulWidget {
  final String groupName;
  final String groupProfilePic;
  final bool isVideo;
  const GroupOutgoingCallScreen({
    Key? key,
    required this.groupName,
    required this.groupProfilePic,
    required this.isVideo,
  }) : super(key: key);

  @override
  ConsumerState<GroupOutgoingCallScreen> createState() => _GroupOutgoingCallScreenState();
}

class _GroupOutgoingCallScreenState extends ConsumerState<GroupOutgoingCallScreen> {
  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(groupCallVMProvider);
    final vm = ref.watch(groupCallVMProvider.notifier);
    ref.listen<GroupCallState>(groupCallVMProvider, (prev, next) {
      if (next.callStatus == CallGroupStatus.connected &&
          next.participants.values.any((p) => p.hasAcceptedCall == "accepted" )) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => GroupActiveCallScreen(
                callId: next.activeCall?.callId ?? '',
              ),
            ),
          );
        }
      }
     //   if (next.error != null && next.error!.isNotEmpty ) {
       //   AppSnackbar.showError(context, next.error!);}

    }
    );


    if ( vm.engine == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 16,
              bottom: 120,
              child: SizedBox(
                width: 120,
                height: 160,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.4)),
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
            ),          Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: widget.groupName,
                    child: CircleAvatar(
                      radius: 75,
                      backgroundImage: CachedNetworkImageProvider(widget.groupProfilePic),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.groupName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // النص حسب حالة المكالمة
                  if (state.callStatus == CallGroupStatus.ringing)
                    Text(
                      vm.ringingText,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  if (state.callStatus == CallGroupStatus.connected)
                    Text(
                      vm.formatDurationForUI(state.callDuration),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SmallCallButton(
                    onTap: () async => await vm.toggleMute(),
                    icon: state.isMuted ? Icons.mic_off : Icons.mic,
                    label: state.isMuted ? 'Muted' : 'Mute',
                  ),
                  const SizedBox(width: 40),
                  BigActionButton(
                    onTap: () async {
                      await vm.cancelGroupCall(state.activeCall?.callId??'');
                    //  await vm.endCallForEveryone();
                      if (mounted) Navigator.of(context).pop();
                    }, icon:  Icons.call_end,colors:Colors.red,

                  ),
                  const SizedBox(width: 40),
                  SmallCallButton(
                    onTap: () async => await vm.toggleSpeaker(),
                    icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                    label: 'Speaker',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }else{
      return Scaffold(
        backgroundColor: Colors.black,

        body: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: AgoraVideoView(
                controller: VideoViewController(
                  rtcEngine: vm.engine!,
                  canvas: const VideoCanvas(uid: 0),
                ),
              ),
            ),

            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.4)),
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
            ),          Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: widget.groupName,
                    child: CircleAvatar(
                      radius: 75,
                      backgroundImage: CachedNetworkImageProvider(widget.groupProfilePic),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.groupName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (state.callStatus == CallGroupStatus.ringing)
                    Text(
                      vm.ringingText,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  if (state.callStatus == CallGroupStatus.connected)
                    Text(
                      vm.formatDurationForUI(state.callDuration),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),

            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SmallCallButton(
                    onTap: () async => await vm.toggleMute(),
                    icon: state.isMuted ? Icons.mic_off : Icons.mic,
                    label: state.isMuted ? 'Muted' : 'Mute',
                  ),
                  const SizedBox(width: 40),
                  BigActionButton(
                    onTap: () async {
                      await vm.cancelGroupCall(state.activeCall?.callId??'');
                      await vm.endCallForEveryone();
                      if (mounted) Navigator.of(context).pop();
                    }, icon:  Icons.call_end,colors:Colors.red,

                  ),
                  const SizedBox(width: 40),
                  SmallCallButton(
                    onTap: () async => await vm.toggleSpeaker(),
                    icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                    label: 'Speaker',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }


  }
}

