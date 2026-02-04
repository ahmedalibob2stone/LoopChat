import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../../contact/presentation/provider/vm/get_app_contacts_viewmodel_provider.dart';
import '../../../../../../contact/presentation/state/get_app_contacts_state.dart';
import '../../../../../../profile/presentation/provider/block/vm/viewmodel_provider.dart';
import '../../../../../../user/presentation/provider/stream_provider/stream_providers.dart';

class SelectContactToBlockScreen extends ConsumerStatefulWidget {
  const SelectContactToBlockScreen({super.key});

  @override
  ConsumerState<SelectContactToBlockScreen> createState() =>
      _SelectContactToBlockScreenState();
}

class _SelectContactToBlockScreenState
    extends ConsumerState<SelectContactToBlockScreen> {
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(
            () => ref.read(getAppContactsViewModelProvider.notifier).loadAppContacts());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(getAppContactsViewModelProvider);
    final currentUser = ref.watch(currentUserStreamProvider).asData?.value;

    ref.listen<GetAppContactsState>(getAppContactsViewModelProvider,
            (previous, next) {
          if (next.status == ContactsStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(next.errorMessage ?? 'Error occurred')),
            );
            Navigator.pop(context);
          }
        });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select contact'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // مربع البحث
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) =>
                  setState(() => searchQuery = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search contacts...',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // Expanded حول ListView مباشرة
          Expanded(
            child: Builder(
              builder: (context) {
                if (state.status == ContactsStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state.status == ContactsStatus.error) {
                  return Center(
                      child: Text(state.errorMessage ?? 'Failed to load contacts'));
                } else if (state.status == ContactsStatus.loaded) {
                  // تصفية جهات الاتصال بناء على البحث
                  final filteredContacts = state.contacts.where((contact) {
                    final name = contact.name.toLowerCase();
                    final phone = contact.phoneNumber.toLowerCase();
                    return name.contains(searchQuery) ||
                        phone.contains(searchQuery);
                  }).toList();

                  if (filteredContacts.isEmpty) {
                    return const Center(child: Text('No matching contacts'));
                  }

                  return ListView.builder(
                    itemCount: filteredContacts.length,
                    itemBuilder: (context, index) {
                      final user = filteredContacts[index];

                      if (currentUser == null) {
                        return const ListTile(
                            title: Text("Loading current user..."));
                      }

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: user.profile.isNotEmpty
                              ? NetworkImage(user.profile)
                              : null,
                          child: user.profile.isEmpty
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        title: Text(user.name),
                        subtitle: Text(user.phoneNumber),
                        trailing: IconButton(
                          icon: const Icon(Icons.block),
                          onPressed: () async {
                            _showLoadingDialog(context);

                            final vm =
                            ref.read(blockUserViewModelProvider.notifier);

                            // عملية الحظر
                            await vm.blockUser(
                              blockedUserId: user.uid,
                            );

                            Navigator.pop(context); // إغلاق Loading dialog
                          },
                        ),
                      );
                    },
                  );
                } else {
                  return Container();
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // Loading Dialog
  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: const [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text("Please wait..."),
          ],
        ),
      ),
    );
  }
}
