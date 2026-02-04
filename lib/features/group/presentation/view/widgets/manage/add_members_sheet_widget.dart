import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/widgets/error/error_widget.dart';
import '../../../../../contact/presentation/provider/vm/get_app_contacts_viewmodel_provider.dart';
import '../../../../../contact/presentation/state/get_app_contacts_state.dart';
import '../../../provider/viewmodel/mange/manage_members_viewmodel_provider.dart';
import '../../contacts_screan.dart';


class AddMembersSheet extends ConsumerWidget {
  final double titleFontSize;
  final double padding;
  final double avatarRadius;
  final double iconSize;

  final String groupId;

  const AddMembersSheet({
    super.key,
    required this.titleFontSize,
    required this.padding,
    required this.avatarRadius,
    required this.iconSize,
    required this.groupId,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(getAppContactsViewModelProvider);
    final vm = ref.read(MangeMembersViewModelProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Builder(
          builder: (context) {

            if (state.status == ContactsStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == ContactsStatus.error) {
              return ErrorScreanWidget(error: state.errorMessage ?? '');
            }

            final contactList = state.contacts;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Select contacts to add",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                SizedBox(
                  height: 400,
                  child: SelectContactsGroup(
                    selectedIndices: ref.watch(MangeMembersViewModelProvider).selectedContactsIndex,
                    onSelectUser: (index, user) {
                      ref.read(MangeMembersViewModelProvider.notifier)
                          .selectUser(index, user);
                    },
                    titleFontSize: titleFontSize,
                    padding: padding,
                    avatarRadius: avatarRadius,
                    iconSize: iconSize,
                  ),
                ),

                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: () {
                    vm.addNewUser(groupId);
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.check),
                  label: const Text("Add Selected Members"),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

}
