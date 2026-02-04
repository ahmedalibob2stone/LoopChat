import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loopchat/features/settings/presentation/screan/settings/privacy/widgets/select_app_contacts/select_contacts_screan_widget.dart';
import '../../../../../../contact/presentation/provider/vm/get_all_app_contacts_viewmodel_provider.dart.dart';
import '../../../../provider/privacy/profile/vm/provider.dart';
import '../../../../viewmodel/privacy/profile/privacy_profile_viewmodel.dart';

class ProfilePhotoPrivacyScreen extends ConsumerWidget {
  const ProfilePhotoPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profilePrivacyProvider);
    final viewModel = ref.read(profilePrivacyProvider.notifier);
    void _handleVisibilitySelection(String visibility) async {
      viewModel.state = viewModel.state.copyWith(selectedVisibility: visibility);

      if (visibility == ProfilePrivacyVisibility.myContactsExcept) {
        final contactsState = ref.read(contactsControllerProvider);
        final allContacts = contactsState.appContacts;
        final selectedUids = await Navigator.push<List<String>>(
          context, MaterialPageRoute(
          builder: (_) => SelectContactsScreen(
              initiallySelected: viewModel.state.excludedUids,
              appContacts: allContacts, nonAppContacts: [],
              onSave:  (selectedUids) async {
            await viewModel.saveChanges();

          }
          ),
        ),
        );
        if (selectedUids != null) {
          viewModel.setExceptUids(selectedUids);
        }

      }
      else {
        await viewModel.setProfilePhotoVisibility(visibility);
        if (!context.mounted) return;
      }}
    return Scaffold(
      appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black,),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text("Profile Photo",style:
      TextStyle(fontWeight: FontWeight.bold,fontSize:20),)

      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
              Container(
                child:Padding(
                  padding: const EdgeInsets.only(left: 20.0,top:20 ),
                  child: Text("How can see Profile Photo",
                      style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
                ),
              ),
              Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:  ProfilePrivacyVisibility.labels.entries.map((entry) {
              final key = entry.key;
              final label = entry.value;

              final isSelected = state.selectedVisibility == key;

              return InkWell(
                onTap: () async {
                  _handleVisibilitySelection(key);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  child: ListTile(
                    title: Text(label,style: TextStyle(fontSize: 15)),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : const Icon(Icons.radio_button_unchecked),
                  ),
                ),
              );
                      }).toList(),

                    ),
            ],
          ),
    );
  }
}