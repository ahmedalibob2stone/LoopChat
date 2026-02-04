import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/call/presentation/view/widgets/big_action_buttom_widget.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../provider/singel call/viewmodel/singel_call_session_viewmodel_provider.dart';
import '../../../states/singel call/singel_call_state.dart';
import '../../widgets/control_button_widget.dart';
class SingleCallCallerScreen extends ConsumerStatefulWidget {
  final String receiverName;
  final String receiverPic;
  final String receiverId;
  const SingleCallCallerScreen({
    Key? key,
    required this.receiverName,
    required this.receiverPic,
    required this.receiverId,
  }) : super(key: key);

  @override
  ConsumerState<SingleCallCallerScreen> createState() => _SingleCallCallerScreenState();
}

class _SingleCallCallerScreenState extends ConsumerState<SingleCallCallerScreen>
    with TickerProviderStateMixin {
  late final AnimationController _avatarPulseController;

  @override
  void initState() {
    super.initState();
    _avatarPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

  }

  @override
  void dispose() {
    _avatarPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(singleCallVMProvider);
    final vm = ref.read(singleCallVMProvider.notifier);
    ref.listen<SingelCallSessionState>(
        singleCallVMProvider,
            (prev, next) {
          if (next.error != null && next.error!.isNotEmpty ) {
            AppSnackbar.showError(context, next.error!);}
        }
    );


    final isConnected = state.callSingleStatus == CallSingleStatus.connected;
    final canControlAudio =
        state.callSingleStatus == CallSingleStatus.connected ||
            state.callSingleStatus == CallSingleStatus.ringing;

    return Scaffold(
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
              top: 150,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  ScaleTransition(
                    scale: Tween(begin: 1.0, end: 1.06).animate(
                      CurvedAnimation(
                        parent: _avatarPulseController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 64,
                      backgroundColor: const Color(0xFFE0E0E0),
                      backgroundImage: widget.receiverPic.isNotEmpty
                          ? CachedNetworkImageProvider(widget.receiverPic)
                          : null,
                      child: widget.receiverPic.isEmpty
                          ? const Icon(Icons.person, size: 50, color: Colors.white)
                          : null,
                    )

                  ),

                  const SizedBox(height: 16),

                  Text(
                    widget.receiverName,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: Colors.white),
                  ),

                  const SizedBox(height: 8),

                  if (!isConnected)
                    Text(
                      'Waiting for answer',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: Colors.white70),
                    ),
                ],
              ),
            ),


            Positioned(
              bottom: 36,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [

                  ControlButton(
                    icon: state.isMuted ? Icons.mic_off : Icons.mic,
                    label: state.isMuted ? 'Muted' : 'Mute',
                    onTap: canControlAudio ? () => vm.toggleMute() : null,
                  ),

                  BigActionButton(
                    key: const ValueKey('end_call'),
                    onTap: () async {
                      if (state.activeCall != null) {
                        await vm.cancelCall(state.activeCall!.callId, widget.receiverId);
                      }
                      if (mounted) Navigator.of(context).pop();
                    },
                    icon: Icons.call_end, colors:Colors.red,
                  ),

                  ControlButton(
                    key: const ValueKey('speaker'),
                    icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                    label: 'Speaker',
                    onTap: canControlAudio ? () => vm.toggleSpeaker() : null,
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
