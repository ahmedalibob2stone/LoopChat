import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../provider/privacy/app lock/vm/app_lock_viewmodel.dart';
import 'app_lock.dart';

class AppLockMainScreen extends ConsumerWidget {
  const AppLockMainScreen({Key? key}) : super(key: key);

  void _showBiometricDialog(BuildContext context, WidgetRef ref) async {
    final vm = ref.read(appLockViewModelProvider.notifier);

    bool authenticated = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Biometric ID'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fingerprint, size: 64, color: Colors.grey),
              const SizedBox(height: 10),
              const Text('Press the fingerprint sensor'),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AppLockPasswordScreen(isSettingUp: true,),
                    ),
                  );
                },
                child: const Text('Use password instead'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  final result = await vm.authenticateWithBiometrics();
                  if (result) {
                    Navigator.pop(context);
                    await vm.loadAppLockData();
                    _showAutoLockOptions(context, ref);
                  }
                } catch (e) {
                  print("Biometric error: $e");
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Biometric authentication failed")),
                  );
                }
              },
              child: const Text('Verify'),
            )

          ],
        );
      },
    );

    // After success, show auto-lock options
    if (authenticated) {
      _showAutoLockOptions(context, ref);
    }
  }

  void _showAutoLockOptions(BuildContext context, WidgetRef ref) {
    final vm = ref.read(appLockViewModelProvider.notifier);
    final state = ref.read(appLockViewModelProvider);

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                state.autoLockOption == 0
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                color: state.autoLockOption == 0 ? Colors.green : null,
              ),
              title: const Text('Auto-lock - Immediately'),
              onTap: () {
                vm.setAutoLock(0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(
                state.autoLockOption == 1
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                color: state.autoLockOption == 1 ? Colors.green : null,
              ),
              title: const Text('Auto-lock - After 1 minute'),
              onTap: () {
                vm.setAutoLock(1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(
                state.autoLockOption == 2
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                color: state.autoLockOption == 2 ? Colors.green : null,
              ),
              title: const Text('Auto-lock - After 30 minutes'),
              onTap: () {
                vm.setAutoLock(2);
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appLockViewModelProvider);
    final vm = ref.read(appLockViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Lock'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Unlock with Biometric ID',style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
            subtitle: const Text(
              'When this feature is enabled, you will need to use your fingerprint or face to unlock the app. You can still answer calls even if the app is locked.',
              style: TextStyle(color: Colors.grey),
            ),
            trailing: Switch(
              value: state.isAppLockEnabled,
              onChanged: (value) async {
                if (value) {
                  // Show biometric dialog
                  _showBiometricDialog(context, ref);
                } else {
                  await vm.updateAppLock(false);
                }
              },
            ),
          ),
          if (state.isAppLockEnabled) ...[
            const Divider(color: Colors.grey),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Auto-lock',
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ListTile(
                    leading: Icon(
                      state.autoLockOption == 0
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      color: state.autoLockOption == 0 ? Colors.green : null,
                    ),
                    title: const Text('Immediately'),
                    onTap: () => vm.setAutoLock(0),
                  ),
                  ListTile(
                    leading: Icon(
                      state.autoLockOption == 1
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      color: state.autoLockOption == 1 ? Colors.green : null,
                    ),
                    title: const Text('After 1 minute'),
                    onTap: () => vm.setAutoLock(1),
                  ),
                  ListTile(
                    leading: Icon(
                      state.autoLockOption == 2
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      color: state.autoLockOption == 2 ? Colors.green : null,
                    ),
                    title: const Text('After 30 minutes'),
                    onTap: () => vm.setAutoLock(2),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
