import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../provider/privacy/auto disappear message/vm/provider.dart';
import '../../../../viewmodel/privacy/auto disappear message/auto_disappearViewModel.dart';

class AutoDisappearSettingsScreen extends ConsumerWidget {
  const AutoDisappearSettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(autoDisappearViewModelProvider);
    final vm = ref.read(autoDisappearViewModelProvider.notifier);
    final options = AutoDisappearViewModel.options;

    if (state.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Disappear Messages ',style:
        TextStyle(fontWeight: FontWeight.bold,fontSize:20),),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top:20 ),
              child: const Text(
                  'Start new chats with auto-disappearing messages set to:',
                  style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            ...List.generate(options.length, (index) {


              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  options[index],
                  style: const TextStyle(fontSize: 15),
                ),
                trailing: Icon(

                state.selectedIndex == index
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: state.selectedIndex == index ? Colors.green : Colors.grey,
                ),
                onTap: () async {
                  await vm.selectOption(index); // مهم الانتظار هنا
                },
              );
            }),
            const SizedBox(height: 24),
            Text(
              state.selectedIndex == 3
                  ? 'When this setting is enabled, all new one-on-one chats will start with auto-disappearing messages set to disappear after the selected duration. This will not affect your existing chats.'
                  : 'This does not affect your current chats. Use this message timer with your existing conversations.',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                'An error occurred: ${state.errorMessage}',
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
