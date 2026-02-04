import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../provider/singel call/viewmodel/singel_call_session_viewmodel_provider.dart';
import '../../../states/singel call/singel_call_state.dart';
import 'active_video_call_screan.dart';

class IncomingCallScreen extends ConsumerWidget {
  final String receiverId;


  const IncomingCallScreen({
    Key? key,
 required this.receiverId
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(singleCallVMProvider.notifier);
    final state = ref.watch(singleCallVMProvider);
    Duration _elapsed = Duration.zero;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child:  AgoraVideoView(
                controller: VideoViewController(
                  rtcEngine:  vm.engine!,
                  canvas: VideoCanvas(uid: 0),
                ),
              ),
            ),
            Positioned(
              top: 30,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  state.callSingleStatus == CallSingleStatus.ringing ? vm.ringingText  :
    vm.formatDurationForUI(state.callDuration),

                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),

            Positioned(
              top: 40,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Text(
                    vm.currentUserName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Incoming Video Call',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              bottom: 40,
              left: 40,
              right: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FloatingActionButton(
                    heroTag: 'decline',
                    onPressed: () async {
                      if (state.activeCall != null) {
                        await vm.declineCall(state.activeCall!.callId??'',receiverId);
                      }
                      await vm.endCall();
                      Navigator.of(context).pop();
                    },
                    backgroundColor: Colors.red,
                    child: Icon(Icons.call_end),
                  ),

                  FloatingActionButton(
                    heroTag: 'accept',
                    onPressed: () async {
                      await vm.acceptCall(state.activeCall!.callId??'',receiverId);
                      if (Navigator.canPop(context)) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ActiveVideoCallScreen(callId: state.activeCall?.callId??'', isVideo: true,
                              receiverId: vm.currentUserUid,),
                          ),
                        );
                      }
                    },
                    backgroundColor: Colors.green,
                    child: Icon(Icons.call),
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
