import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loopchat/features/settings/presentation/screan/settings/privacy/widgets/select_app_contacts/select_contacts_screan_widget.dart';
import '../../../../../../contact/presentation/provider/vm/get_all_app_contacts_viewmodel_provider.dart.dart';
import '../../../../provider/privacy/links/vm/provider.dart';

class ProfileLinksPrivacyScreen extends ConsumerStatefulWidget {
  const ProfileLinksPrivacyScreen({super.key});

  @override
  ConsumerState<ProfileLinksPrivacyScreen> createState() =>
      _ProfileLinksPrivacyScreenState();
}

class _ProfileLinksPrivacyScreenState
    extends ConsumerState<ProfileLinksPrivacyScreen> {
  String _selectedOption = 'everyone';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(linksPrivacyViewModelProvider);

      if (state.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.message!)),
        );
        ref.read(linksPrivacyViewModelProvider.notifier).clearMessages();
      }

      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.error!), backgroundColor: Colors.red),
        );
        ref.read(linksPrivacyViewModelProvider.notifier).clearMessages();
      }
    });
    Future.microtask(() => ref.read(linksPrivacyViewModelProvider.notifier).loadLinksPrivacy());
  }

  Future<void> _onOptionSelected(String value) async {
    // تحديث الاختيار محلياً فوراً للـ UI
    setState(() {
      _selectedOption = value;
    });

    final notifier = ref.read(linksPrivacyViewModelProvider.notifier);

    if (value == 'contacts_except') {
      final contactsState = ref.read(contactsControllerProvider);
      final allContacts = contactsState.appContacts;

      final selectedUids = await Navigator.push<List<String>>(
        context,
        MaterialPageRoute(
          builder: (_) => SelectContactsScreen(
            initiallySelected: notifier.state.exceptUids,
            appContacts: allContacts,
            nonAppContacts: [],
          ),
        ),
      );

      if (selectedUids != null) {
        await notifier.updateLinksPrivacy(value, selectedUids);
      }
    } else {
      await notifier.updateLinksPrivacy(value);
    }
  }

  Widget _buildOption(String label, String value) {
    return ListTile(
      title: Text(label, style: const TextStyle(fontSize: 16)),
      trailing: _selectedOption == value
          ? const Icon(Icons.check_circle, color: Colors.green)
          : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      onTap: () => _onOptionSelected(value),
    );
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(linksPrivacyViewModelProvider);
    _selectedOption = state.visibility; // خذ القيمة من الحالة

    return Scaffold(
      appBar: AppBar(
        title: const Text(' Links',style: const TextStyle(fontSize: 20,fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text('Who Can See My Links',style: const TextStyle(fontSize: 17,
                fontWeight: FontWeight.bold)),
          ),
          SizedBox(height: 10,),
          _buildOption('Everyone', 'everyone'),
          _buildOption('My Contacts', 'my_contacts'),
          _buildOption('My Contacts Except...', 'contacts_except'),
          _buildOption('Nobody', 'nobody'),
        ],
      ),
    );
  }
}
