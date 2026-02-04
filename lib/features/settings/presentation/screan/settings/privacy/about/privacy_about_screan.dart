import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/settings/presentation/screan/settings/privacy/widgets/select_app_contacts/select_contacts_screan_widget.dart';

import '../../../../../../contact/presentation/provider/vm/get_all_app_contacts_viewmodel_provider.dart.dart';
import '../../../../provider/privacy/about/vm/provider.dart';

class AboutPrivacyScreen extends ConsumerStatefulWidget {
  const AboutPrivacyScreen({super.key});

  @override
  ConsumerState<AboutPrivacyScreen> createState() => _AboutPrivacyScreenState();
}

class _AboutPrivacyScreenState extends ConsumerState<AboutPrivacyScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aboutPrivacyViewModelProvider);
    final vm = ref.read(aboutPrivacyViewModelProvider.notifier);

    void onOptionChanged(String? value) async {
      if (value == null) return;

      if (value == 'contacts_except') {
        final contactsState = ref.read(contactsControllerProvider);
        final allContacts = contactsState.appContacts;

        // إرسال جهات الاتصال بشكل صحيح إلى شاشة الاختيار
        final selectedUids = await Navigator.push<List<String>>(
          context,
          MaterialPageRoute(
            builder: (_) => SelectContactsScreen(
              initiallySelected: vm.state.exceptUids,
              appContacts: allContacts,
              nonAppContacts: [],
              onSave:  (selectedUids) async {
                await vm.saveSettings();

                if (mounted) {
                  final currentState = ref.read(aboutPrivacyViewModelProvider);
                  if (currentState.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(currentState.errorMessage!)),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Privacy settings updated successfully')),
                    );
                  }
                }
          },
            ),
          ),
        );

        if (selectedUids != null) {
          vm.setExceptUids(selectedUids);
        }
      }

      vm.setVisibility(value);
    }

    void onSave() async {
      await vm.saveSettings();

      if (mounted) {
        final currentState = ref.read(aboutPrivacyViewModelProvider);
        if (currentState.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(currentState.errorMessage!)),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Privacy settings updated successfully')),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("About",
          style: const TextStyle(fontSize: 20,fontWeight: FontWeight.bold))),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20.0,top:25 ),
            child: Text("How can see About",
                style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
          ),
          RadioListTile<String>(
            title: const Text("Everyone",style: const TextStyle(fontSize: 15)),
            value: 'everyone',
            groupValue: state.visibility,
            onChanged: onOptionChanged,
            activeColor: Colors.green,

            controlAffinity: ListTileControlAffinity.trailing, // لإظهار الراديو على اليمين
          ),
          RadioListTile<String>(
            title: const Text("My Contacts",style: const TextStyle(fontSize: 15)),
            value: 'contacts',
            groupValue: state.visibility,
            onChanged: onOptionChanged,
            activeColor: Colors.green,
            controlAffinity: ListTileControlAffinity.trailing,
          ),
          RadioListTile<String>(
            title: const Text("My Contacts Except...",style: const TextStyle(fontSize: 15)),
            value: 'contacts_except',
            groupValue: state.visibility,
            onChanged: onOptionChanged,
            activeColor: Colors.green,
            controlAffinity: ListTileControlAffinity.trailing,
            subtitle: state.visibility == 'contacts_except' && state.exceptUids.isNotEmpty
                ? Text('${state.exceptUids.length} contact(s) selected')
                : null,
          ),
          RadioListTile<String>(
            title: const Text("Nobody",style: const TextStyle(fontSize: 15)),
            value: 'nobody',
            groupValue: state.visibility,
            onChanged: onOptionChanged,
            activeColor: Colors.green,
            controlAffinity: ListTileControlAffinity.trailing,
          ),
          const Spacer(),

        ],
      ),
    );
  }
}
