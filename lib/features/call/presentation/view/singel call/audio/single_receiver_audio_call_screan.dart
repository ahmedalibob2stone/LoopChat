import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/call/presentation/view/widgets/big_action_buttom_widget.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../provider/singel call/viewmodel/singel_call_session_viewmodel_provider.dart';
import '../../../states/singel call/singel_call_state.dart';
import '../../widgets/control_button_widget.dart';


class SingleCallReceiverScreen extends ConsumerStatefulWidget {
  const SingleCallReceiverScreen({
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<SingleCallReceiverScreen> createState() =>
      _SingleCallReceiverScreenState();
}

class _SingleCallReceiverScreenState
    extends ConsumerState<SingleCallReceiverScreen> with TickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(singleCallVMProvider);
    final vm = ref.read(singleCallVMProvider.notifier);

    ref.listen<SingelCallSessionState>(
      singleCallVMProvider,
          (prev, next) {
        if (!mounted) return;
        if (next.error != null && next.error!.isNotEmpty) {
          AppSnackbar.showError(context, next.error!);
        }
      },
    );


    final isConnected = state.callSingleStatus == CallSingleStatus.connected;
    final canControlAudio =
        state.callSingleStatus == CallSingleStatus.ringing;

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
                  :    Positioned.fill(
                child: Container(
                  color: Colors.black26,
                ),
              ),
            ),

            if (isConnected)
              Positioned(
                top: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
    vm.formatDurationForUI(state.callDuration)
,                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            Positioned(
              top: MediaQuery.of(context).size.height * 0.20,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  ScaleTransition(
                    scale: Tween(begin: 1.0, end: 1.05).animate(
                      CurvedAnimation(
                          parent: _pulse, curve: Curves.easeInOut),
                    ),
                    child: CircleAvatar(
                      radius: 72,
                      backgroundImage: vm.currentProfile.isNotEmpty
                          ? NetworkImage(vm.currentProfile)
                      as ImageProvider
                          : null,
                      child: vm.currentUserName.isEmpty
                          ? Icon(Icons.person,
                          size: 72, color: Colors.white)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    vm.currentUserName,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (!isConnected)
                    Text(
                      'Incoming voice call',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                      ),
                    ),
                ],
              ),
            ),



            if (isConnected)
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceEvenly,
                  children: [
                    ControlButton(
                      icon: state.isMuted
                          ? Icons.mic_off
                          : Icons.mic,
                      label: state.isMuted ? 'Muted' : 'Mute',
                      onTap: canControlAudio
                          ? () => vm.toggleMute()
                          : null,
                    ),

                    BigActionButton(
                      onTap: () async {

                        await vm.endCall();
                        Navigator.of(context).pop();
                      },
                      icon: Icons.call_end, colors:Colors.red,
                    ),

                    ControlButton(
                      icon: state.isSpeakerOn
                          ? Icons.volume_up
                          : Icons.volume_off,
                      label: 'Speaker',
                      onTap: () async =>
                      await vm.toggleSpeaker(),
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
