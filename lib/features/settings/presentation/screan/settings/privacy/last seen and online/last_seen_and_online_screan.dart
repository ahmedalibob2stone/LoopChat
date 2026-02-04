  import 'package:flutter/material.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import 'package:loopchat/features/settings/presentation/screan/settings/privacy/widgets/select_app_contacts/select_contacts_screan_widget.dart';
  import '../../../../../../contact/presentation/provider/vm/get_all_app_contacts_viewmodel_provider.dart.dart';
import '../../../../provider/privacy/last seen and online/vm/provider.dart';
import '../../../../viewmodel/privacy/last seen and online/privacy_settings_viewmodel.dart';
  class LastSeenAndOnlineScreen extends ConsumerWidget {
    const LastSeenAndOnlineScreen({super.key});

    @override
    Widget build(BuildContext context, WidgetRef ref) {
      final state = ref.watch(lastSeenAndOnlineViewModelProvider);
      final viewModel = ref.read(lastSeenAndOnlineViewModelProvider.notifier);

      void showSnackBar(String message) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)));
      }

      ref.listen<LastSeenAndOnlineState>(
        lastSeenAndOnlineViewModelProvider,
            (previous, next) {
          if (previous?.error != next.error && next.error != null) {
            showSnackBar(next.error!);
          }
        },
      );
      void _handleselectedOnline(String selectedOnlineVisibility,) async {
        viewModel.state = viewModel.state.copyWith(selectedOnlineVisibility:
        selectedOnlineVisibility,);
        if (selectedOnlineVisibility ==
            AndOnlinePrivacyVisibility.myContactsExcept) {
          final contactsState = ref.read(contactsControllerProvider);
          final allContacts = contactsState.appContacts;
          final selectedUids = await Navigator.push<List<String>>(
            context, MaterialPageRoute(
            builder: (_) =>
                SelectContactsScreen(
                    initiallySelected: viewModel.state.excludedUids,
                    appContacts: allContacts, nonAppContacts: [],
                    onSave: (selectedUids) async {
                      await viewModel.saveExcludedUids();
                    }
                ),
          ),
          );
          if (selectedUids != null) {
            viewModel.setExceptUids(selectedUids);
          }
        }
        else {
          await viewModel.setOnlineVisibility(selectedOnlineVisibility);
          if (!context.mounted) return;
        }
      }
      void _handleselectedlastSeenVisibility(
          String selectedlastSeenVisibility,) async {
        viewModel.state = viewModel.state.copyWith(selectedlastSeenVisibility:
        selectedlastSeenVisibility,);
        if (selectedlastSeenVisibility ==
            LastSeenPrivacyVisibility.myContactsExcept) {
          final contactsState = ref.read(contactsControllerProvider);
          final allContacts = contactsState.appContacts;
          final selectedUids = await Navigator.push<List<String>>(
            context, MaterialPageRoute(
            builder: (_) =>
                SelectContactsScreen(
                    initiallySelected: viewModel.state.excludedUids,
                    appContacts: allContacts, nonAppContacts: [],
                    onSave: (selectedUids) async {
                      await viewModel.saveExcludedUids();
                    }
                ),
          ),
          );
          if (selectedUids != null) {
            viewModel.setExceptUids(selectedUids);
          }
        }
        else {
          await viewModel.setLastSeenVisibility(selectedlastSeenVisibility);
          if (!context.mounted) return;
        }
      }

      return Scaffold(

          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },

            ),
            centerTitle: false,
            title: const Text('Last Seen & Online',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),


          ),

          body:state.isLoading
      ? const Center(child: CircularProgressIndicator())
          :  Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20.0,top:20 ),
                child: Text("How can see last seen ",
                    style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
              ),
              Column(
                children: AndOnlinePrivacyVisibility.labels.entries.map((
                    entry) {
                  final key = entry.key;
                  final label = entry.value;

                  final isSelected = state.selectedOnlineVisibility == key;

                  return InkWell(
                    onTap: () async {
                      _handleselectedOnline(key);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(label, style: TextStyle(fontSize: 15)),
                        trailing: isSelected
                            ? const Icon(
                            Icons.check_circle, color: Colors.green)
                            : const Icon(Icons.radio_button_unchecked),
                      ),
                    ),
                  );
                }).toList(),

              ),
              Padding(
                padding: const EdgeInsets.only(left: 20.0,top:20 ),
                child: Text("How can see online ",
                    style: const TextStyle(fontSize: 17,fontWeight: FontWeight.bold)),
              ),
              Column(
                children: LastSeenPrivacyVisibility.labels.entries.map((entry) {
                  final key = entry.key;
                  final label = entry.value;

                  final isSelected = state.selectedlastSeenVisibility == key;

                  return InkWell(
                    onTap: () async {
                      _handleselectedlastSeenVisibility(key);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(label, style: TextStyle(fontSize: 15)),
                        trailing: isSelected
                            ? const Icon(
                            Icons.check_circle, color: Colors.green)
                            : const Icon(Icons.radio_button_unchecked),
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


