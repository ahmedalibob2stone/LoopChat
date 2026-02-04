import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/call/presentation/view/singel%20call/audio/single_receiver_audio_call_screan.dart';
import '../../../provider/singel call/viewmodel/singel_call_session_viewmodel_provider.dart';
import '../../../states/singel call/singel_call_state.dart';
import '../../widgets/big_action_buttom_widget.dart';

class IncomingCallScreen extends ConsumerWidget {
  final String receiverId;

  const IncomingCallScreen({super.key, required this.receiverId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(singleCallVMProvider);
    final vm = ref.read(singleCallVMProvider.notifier);
    ref.listen<SingelCallSessionState>(
      singleCallVMProvider,
          (prev, next) {
        if (prev?.callSingleStatus != next.callSingleStatus &&
            next.callSingleStatus == CallSingleStatus.connected) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const SingleCallReceiverScreen(),
            ),
          );
        }   else if (next.callSingleStatus == CallSingleStatus.ended) {
             Navigator.of(context).pop();
        }
      },
    );



    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: vm.currentProfile.isNotEmpty
                  ? Image.network(
                vm.currentProfile,
                fit: BoxFit.cover,
              )
                  : Container(color: Colors.black),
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
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),

            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 64,
                    backgroundColor: const Color(0xFFE0E0E0),
                    backgroundImage: vm.currentProfile.isNotEmpty
                        ? CachedNetworkImageProvider(vm.currentProfile)
                        : null,
                    child:vm.currentProfile.isEmpty
                        ? const Icon(Icons.person, size: 50, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    vm.currentUserName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BigActionButton(
                    key: const ValueKey('accept'),
                    onTap: () async {

                        await vm.acceptCall(state.activeCall!.callId??'',receiverId);

                    },
                    icon: Icons.call,
                    colors: Colors.green,
                  ),

                  BigActionButton(
                    key: const ValueKey('decline'),
                    onTap: () async {
                      if (state.activeCall != null) {
                        await vm.declineCall(state.activeCall!.callId??'',receiverId);
                      }

                     Navigator.of(context).pop();


                    },
                    icon: Icons.call_end,
                    colors: Colors.red,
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
