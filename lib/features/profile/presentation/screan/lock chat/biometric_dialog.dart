import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/lock/viewmodel/provider.dart';

import '../../provider/lock/viewmodel/provider.dart';
import '../../state/lock/chat_lock_state.dart';
class BiometricDialogCentered extends ConsumerWidget {
  final String chatId;
  const BiometricDialogCentered({required this.chatId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatLockState = ref.watch(chatLockViewModelProvider(chatId));



    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: 200,
        height: 200,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fingerprint, size: 60, color: Colors.blue),
              const SizedBox(height: 20),
              chatLockState.isAuthenticating
                  ? const Text('Place your finger', style: TextStyle(fontSize: 16))
                  : Text(
                chatLockState.errorMessage ?? '',
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 20),
              if (!chatLockState.isAuthenticating && chatLockState.errorMessage != null)
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(chatLockViewModelProvider(chatId).notifier)
                        .authenticateAndToggleLock(chatId);
                  },
                  child: const Text('Try Again'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
