import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/call/domain/entites/call entities/call_entity.dart';
import '../../../features/call/presentation/provider/group call/stream/provider.dart';
import '../../../features/call/presentation/provider/group call/viewmodel/group_call_session_viewmodel_provider.dart';
import '../../../features/call/presentation/provider/singel call/stream provider/provider.dart';
import '../../../features/call/presentation/provider/singel call/viewmodel/get_singel_call_viewmodel_provider.dart';
import '../../../features/call/presentation/view/group call/video/group_incoming_call_screan.dart';
import '../../../features/call/presentation/view/singel call/audio/incomming_audio_call_screan.dart';
import '../../../features/call/presentation/view/singel call/audio/single_receiver_audio_call_screan.dart';
import '../../../features/user/presentation/provider/stream_provider/stream_providers.dart';

class AppLifecycleController {
  final WidgetRef ref;
  final GlobalKey<NavigatorState> navigatorKey;

  ProviderSubscription<dynamic>? sub1;
  ProviderSubscription<dynamic>? sub2;
  ProviderSubscription<dynamic>? sub3;

  AppLifecycleController({
    required this.ref,
    required this.navigatorKey,
  });

  void initListeners() {
    sub1 = ref.listenManual(singleCallListenerProvider, (previous, next) {
      final call = next.activeCall;
      if (call == null) return;

      final currentUserId = ref.read(singleCallListenerProvider.notifier).currentUserId;
      if (currentUserId == null) return;

      final isReceiver =
          currentUserId == call.receiverId &&
              call.status == CallStatus.ringing;

      if (!isReceiver) return;

      if (isReceiver) {
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => const SingleCallReceiverScreen(),
          ),
        );
      }
    });

    sub2 = ref.listenManual(incomingCallStreamProvider, (previous, next) {
      if (next is AsyncData) {
        final call = next.value;
        if (call == null) return;

        final currentUserId = ref.read(singleCallListenerProvider.notifier).currentUserId;
        if (currentUserId == null) return;

        final isReceiver =
            currentUserId == call.receiverId &&
                call.status == CallStatus.ringing;

        if (!isReceiver) return;

        if (isReceiver) {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => IncomingCallScreen(receiverId:  call.receiverId),
            ),
          );
        }
      }
    });


    final activeGroupCall = ref.read(groupCallVMProvider).activeCall;
    if (activeGroupCall != null) {
      final groupId = activeGroupCall.groupId;

      sub3 = ref.listenManual(incomingCallGroupStreamProvider(groupId), (previous, next) {
        if (next is AsyncData) {
          final call = next.value;
          if (call == null) return;

          final currentUser = ref.read(currentUserStreamProvider).value;
          if (currentUser == null) return;

          final isReceiver = call.membersUid.contains(currentUser.uid) &&
              currentUser.uid != call.callerId&&
              call.status == CallStatus.ringing;
          if (!isReceiver) return null;
          if (isReceiver) {
            navigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (_) => GroupIncomingCallScreen(),
              ),
            );
          }
        };
      });
    }
  }

  void dispose() {
    sub1?.close();
    sub2?.close();
    sub3?.close();
  }
}
