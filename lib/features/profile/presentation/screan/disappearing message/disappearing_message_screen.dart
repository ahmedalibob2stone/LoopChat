import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../../chat/domain/entities/message/message_entity.dart';
import '../../provider/disappearing message/provider.dart';
import '../../viewmodel/disappearing message/disappearing_message_viewmodel.dart';

class DisappearingMessageScreen extends ConsumerStatefulWidget {
  final String chatId;

  const DisappearingMessageScreen({
    required this.chatId,
    super.key,
  });

  @override
  ConsumerState<DisappearingMessageScreen> createState() =>
      _DisappearingMessageScreenState();
}

class _DisappearingMessageScreenState
    extends ConsumerState<DisappearingMessageScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = ref.read(disappearingMessageControllerProvider.notifier);
      controller.startListeningSetting(chatId: widget.chatId);
    });
  }

  @override
  void dispose() {
    final controller = ref.read(disappearingMessageControllerProvider.notifier);
    controller.stopListening();
    super.dispose();
  }



  Future<void> _handleOptionTap({
    required int durationInHours,
    required bool isEnabled,
  }) async {
    final controller = ref.read(disappearingMessageControllerProvider.notifier);

    await controller.setSetting(
      chatId: widget.chatId,
      durationInHours: durationInHours,
      isEnabled: isEnabled,
    );
    await Future.delayed(const Duration(milliseconds: 300));

  }


  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(disappearingMessageControllerProvider);
    final controller = ref.read(disappearingMessageControllerProvider.notifier);

    final currentHours = vm.tempSelectedHours ?? vm.currentSetting?.durationInHours ?? 0;
    final isEnabled = vm.tempIsEnabled ?? vm.currentSetting?.isEnabled ?? false;

    final isLoading = vm.isLoading; // استخدام isLoading من الVM

    ref.listen<DisappearingMessageState>(
      disappearingMessageControllerProvider,
          (previous, next) {
        if (next.errorMessage != null &&
            next.errorMessage != previous?.errorMessage) {
          AppSnackbar.showError(context, next.errorMessage!);
        }

        if (next.lastOperationSuccess &&
            next.lastOperationSuccess != previous?.lastOperationSuccess) {
          AppSnackbar.showSuccess(context, "Settings updated successfully ");
        }
      },
    );

    final currentSetting = vm.currentSetting;


    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Disappearing Messages',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        actions: [Container(width: 48)],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Choose how long messages will remain visible before disappearing from your device only.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Options
                _buildOption(
                  title: 'Off',
                  subtitle: 'Messages will not disappear',
                  selected: !isEnabled || currentHours == 0,

                  onTap: () => _handleOptionTap(
                    durationInHours: 0,
                    isEnabled: false,
                  ),
                ),
                _buildOption(
                  title: '24 hours',
                  subtitle: 'Messages disappear after 24 hours',
                  selected: isEnabled && currentHours == 24,
                  onTap: () => _handleOptionTap(
                    durationInHours: 24,
                    isEnabled: true,
                  ),
                ),
                _buildOption(
                  title: '7 days',
                  subtitle: 'Messages disappear after 7 days',
                  selected: isEnabled && currentHours == 168,
                  onTap: () => _handleOptionTap(
                    durationInHours: 168,
                    isEnabled: true,
                  ),
                ),
                _buildOption(
                  title: '90 days',
                  subtitle: 'Messages disappear after 90 days',
                  selected: isEnabled && currentHours == 2160,
                  onTap: () => _handleOptionTap(
                    durationInHours: 2160,
                    isEnabled: true,
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<List<MessageEntity>>(
                    stream: controller.filteredMessagesStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error while loading messages:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      }

                      final messages = snapshot.data ?? [];


                      return ListView.builder(
                        itemCount: messages.length,
                        itemBuilder: (context, i) {
                          final msg = messages[i];
                          return ListTile(
                            leading: const Icon(Icons.message_outlined),
                            title: Text(msg.text),
                            subtitle: Text(
                              msg.time.toString(),
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          if (isLoading)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: const Align(
                        //    alignment: Alignment.center,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        selected ? Icons.check_circle : Icons.radio_button_unchecked,
        color: selected ? Colors.green : null,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: selected
          ? const Text('Active', style: TextStyle(color: Colors.green))
          : null,
    );
  }
}
