import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/lock/viewmodel/provider.dart';
import 'biometric_dialog.dart';

class LockChatTile extends ConsumerWidget {
  final String chatId;

  const LockChatTile({required this.chatId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatLockState = ref.watch(chatLockViewModelProvider(chatId));
    final chatLockNotifier = ref.read(chatLockViewModelProvider(chatId).notifier);

    return ListTile(
      leading: const Icon(Icons.lock_clock_outlined, color: Colors.grey),
      title: const Text(
        "Lock and hide this chat on this device",
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      trailing: chatLockState.isLoading
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      )
          : Switch(
        value: chatLockState.isLocked,
        onChanged: (_) async {
          if (!chatLockState.isLoading) {
            showDialog(
              context: context,
              builder: (_) => BiometricDialogCentered(chatId: chatId),
            );
          }
        },
      ),
      subtitle: chatLockState.errorMessage != null
          ? Text(chatLockState.errorMessage!, style: const TextStyle(color: Colors.red))
          : null,
    );
  }
}