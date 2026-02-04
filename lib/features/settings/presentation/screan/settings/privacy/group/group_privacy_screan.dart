import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loopchat/features/settings/presentation/screan/settings/privacy/widgets/select_app_contacts/select_contacts_screan_widget.dart';
import '../../../../../../contact/presentation/provider/vm/get_all_app_contacts_viewmodel_provider.dart.dart';
import '../../../../provider/privacy/group/vm/viewmodel_provider.dart';
import '../../../../viewmodel/privacy/group/group_privacy_viewmodel.dart';

class GroupPrivacyScreen extends ConsumerWidget {
  const GroupPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(groupPrivacyViewModelProvider);
    final viewModel = ref.read(groupPrivacyViewModelProvider.notifier);

    void _handleVisibilitySelection(String visibility) async {
      // حدث state فورًا لتحديث الـ UI
      viewModel.state = viewModel.state.copyWith(selectedVisibility: visibility);

      if (visibility == GroupPrivacyOptions.myContactsExcept) {
        final contactsState = ref.read(contactsControllerProvider);
        final allContacts = contactsState.appContacts;

        final selectedUids = await Navigator.push<List<String>>(
          context,
          MaterialPageRoute(
            builder: (_) => SelectContactsScreen(
              initiallySelected: viewModel.state.excludedUids,
              appContacts: allContacts,
              nonAppContacts: [],
              onSave: (selectedUids) async {
                await viewModel.saveExcludedContacts();

              },
            ),
          ),
        );

        if (selectedUids != null) {
          viewModel.setExceptUids(selectedUids);
        }
      }
      else {
        await viewModel.setVisibility(visibility);
        if (!context.mounted) return;


      }
    }


    return Scaffold(
      appBar: AppBar(title: const Text("Group Privacy",
          style: const TextStyle(fontSize: 20,fontWeight: FontWeight.bold))),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20.0,top:20 ),
            child: Text("How can add me to groups",
            style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
          ),
          state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: GroupPrivacyOptions.labels.entries.map((entry) {
              final key = entry.key;
              final label = entry.value;
              final isSelected = state.selectedVisibility == key;

              return InkWell(
                onTap: () async {
                  _handleVisibilitySelection(key);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    title: Text(label, style: const TextStyle(fontSize: 15),),
                    trailing: state.selectedVisibility == key
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
                  ),
                ),
              );

            }).toList(),
          ),
        ],
      )
    );
  }
}