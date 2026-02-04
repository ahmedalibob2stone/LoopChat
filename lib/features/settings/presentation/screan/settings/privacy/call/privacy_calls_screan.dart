import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../provider/privacy/calls/vm/viewmodel_provider.dart';

class PrivacyCallsScreen extends ConsumerWidget {
  const PrivacyCallsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(privacyCallsViewModelProvider);
    final viewModel = ref.read(privacyCallsViewModelProvider.notifier);

    ref.listen(privacyCallsViewModelProvider, (prev, next) {
      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      } else if (next.successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.successMessage!)),
        );
      }
    });
    return Scaffold(
      appBar: AppBar(
          title: const Text("Calls",
              style: const TextStyle(fontSize: 20,fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Silence Unknown Callers" ,style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
            subtitle: const Text(
              "Incoming calls from unknown numbers will be silenced, but they will still appear in the Calls tab and notifications.",
              style: TextStyle(color: Colors.grey),
            ),
            value: state.silenceUnknownCallers,
            onChanged: (value) async {
              await viewModel.toggleSilenceSetting(value);
            },
          ),

        ],
      ),
    );
  }
}
//