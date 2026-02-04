

  import 'package:agora_rtc_engine/agora_rtc_engine.dart';
  import 'package:flutter/cupertino.dart';
  import 'package:flutter/material.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';

  import '../../../provider/group call/viewmodel/group_call_session_viewmodel_provider.dart';
  import 'group_active_call_screan.dart';

  class GroupIncomingCallScreen extends ConsumerWidget {
    final bool isVideo;

    const GroupIncomingCallScreen({
      Key? key,


      this.isVideo = true,
    }) : super(key: key);

    @override
    Widget build(BuildContext context, WidgetRef ref) {
      final vm = ref.read(groupCallVMProvider.notifier);
      final state = ref.watch(groupCallVMProvider);
      final localSlot = state.participants.isNotEmpty ? state.participants.values.first : null;
      final localUid = vm.localUid;

      final participants = state.participants.values.toList();

      final remoteParticipant = participants
          .firstWhere((p) => p.uid != localUid, orElse: () => participants.first);

      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              if (vm.engine != null)
                Positioned.fill(
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child:
                    Positioned.fill(
                      child: AgoraVideoView(
                        controller: VideoViewController(
                          rtcEngine: vm.engine!,
                          canvas: VideoCanvas(uid: 0),
                        ),
                      ),
                    ),


                  ),
                ),
              ),

              Positioned(
                top: 60,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Text('Ringing...', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text(state.activeCall!.groupId, style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),

              // Middle: caller info
              Positioned(
                top: 180,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    CircleAvatar(radius: 48, backgroundColor: Colors.grey[800], child: Text(vm.currentUserName[0])),
                    SizedBox(height: 12),
                    Text(vm.currentUserName, style: TextStyle(color: Colors.white)),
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
                      backgroundColor: Colors.red,
                      onPressed: () async {
                        await vm.declineGroupCall(state.activeCall?.callId??'');
                        if (Navigator.canPop(context)) Navigator.of(context).pop();
                      },
                      child: Icon(Icons.call_end),
                    ),
                    FloatingActionButton(
                      heroTag: 'accept',
                      backgroundColor: Colors.green,
                      onPressed: () async {
                        // Accept and join
                        await vm.acceptGroupCall(state.activeCall?.callId??'');
                        if (Navigator.canPop(context)) {

                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (_) => GroupActiveCallScreen(callId: state.activeCall?.callId??'')),
                          );
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => GroupActiveCallScreen(callId: state.activeCall?.callId??'')),
                          );
                        }

                      },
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