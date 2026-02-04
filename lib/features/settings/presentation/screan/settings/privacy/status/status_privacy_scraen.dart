import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../provider/privacy/statu/vm/status_privascy_viewmodel.dart';
import '../../../../viewmodel/privacy/statu/status_privacy_viewmodel.dart';
import 'my_contact_exception_screan.dart';
import 'onlyshare_with_screan.dart';

class StatusPrivacyScreen extends ConsumerWidget {
  const StatusPrivacyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(statusPrivacyProvider);
    final vm = ref.read(statusPrivacyProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(),
        title: const Text('Status Privacy',style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Who can see my new status?',
            style: TextStyle(fontWeight: FontWeight.bold,fontSize: 17)),

            const SizedBox(height: 16),

            // الخيارات الثلاثة
            _buildOption(
              context,
              selected: state.selectedOption == StatusPrivacyOptionUI.allContacts,
              title: 'All Contacts',
              subtitle: null,
              onTap: () {
                vm.selectOption(StatusPrivacyOptionUI.allContacts);
                vm.applyChanges();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Successful Update Settings')),
                );
              },
            ),

            _buildOption(
              context,
              selected: state.selectedOption == StatusPrivacyOptionUI.contactsExcept,
              title: 'My contacts except...',
              subtitle: 'Excluded ${state.excludedCount} people',
              onTap: () {
                vm.selectOption(StatusPrivacyOptionUI.contactsExcept);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ContactsExceptScreen()),
                );

              },
            ),

            _buildOption(
              context,
              selected: state.selectedOption == StatusPrivacyOptionUI.shareWithOnly,
              title: 'Share with only...',
              subtitle: 'Included ${state.includedCount} people',
              onTap: () {
                vm.selectOption(StatusPrivacyOptionUI.shareWithOnly);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ShareWithOnlyScreen()),
                );
              },

            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
      BuildContext context, {
        required bool selected,
        required String title,
        String? subtitle,
        required VoidCallback onTap,
      }) {
    return ListTile(
      onTap: onTap,
      title: Text(title,style: TextStyle(fontSize: 17),),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.grey,fontSize: 12)) : null,
      trailing: Icon(
        selected ? Icons.check_circle : Icons.circle_outlined,
        color: selected ? Colors.green : Colors.grey,
      ),
    );
  }

}
