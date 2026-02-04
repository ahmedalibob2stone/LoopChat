
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../provider/viewmodel/info/group_info_viewmodel_provider.dart';
import '../../../provider/viewmodel/info/update_group_info_viewmodel_provider.dart';

class EditGroupNameDialog extends ConsumerWidget {
  final String groupId;
  final String currentName;

  const EditGroupNameDialog({required this.groupId, required this.currentName, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateVM = ref.read(updateGroupInfoViewModelProvider.notifier);
    final controller = TextEditingController(text: currentName);

    return AlertDialog(
      title: const Text('Edit Group Name'),
      content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Group Name')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: () async {
            if (!context.mounted) return;
            Navigator.pop(context);

            await updateVM.updateGroupInfo(
              groupId: groupId,
              newName: controller.text.trim().isEmpty ? null : controller.text.trim(),
              isNameOnly: true,
            );

            ref.read(groupInfoViewModelProvider.notifier).listenToGroup(groupId);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
