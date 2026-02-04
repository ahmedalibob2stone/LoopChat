import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/page_routes.dart';
import '../provider/vm/get_all_app_contacts_viewmodel_provider.dart.dart';
import '../state/get_all_contacts_state.dart';
import 'widget/contacts_card.dart';

class ContactsScrean extends ConsumerWidget {
  const ContactsScrean({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double listTilePadding = screenWidth * 0.02;
    final double appBarFontSize = screenWidth * 0.05;

    final contactsState = ref.watch(contactsControllerProvider);
    final contactsVm = ref.watch(contactsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.kkPrimaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ' Contacts',
              style: TextStyle(color: Colors.white, fontSize: appBarFontSize),
            ),

            ]
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search,color: Colors.white,)),
          if (contactsState.status == ContactsLoadStatus.loading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              ),
            )
          else
            IconButton(
              onPressed: () {
                ref.read(contactsControllerProvider.notifier).refreshContacts(
                  showMessage: (msg) {
                    AppSnackbar.showError(context, msg);
                  },
                );
              },
              icon: const Icon(Icons.refresh, color: Colors.white),
            ),


        ],
      ),
      body: Builder(builder: (context) {




        final vm = ref.watch(contactsControllerProvider.notifier);

        final appContacts = vm.filteredAppContacts;
        final nonAppContacts = vm.filteredNonAppContacts;

        return ListView(
          padding: EdgeInsets.symmetric(vertical: listTilePadding),
          children: [
            // مستخدمو التطبيق
            if (appContacts.isNotEmpty) ...[
              ...appContacts.map(
                    (user) => Padding(
                  padding: EdgeInsets.symmetric(vertical: listTilePadding / 2),
                  child: ContactCard(
                    contactSource: user,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        PageRouter.MobileChatScreen,
                        arguments: {
                          'name': user.name,
                          'uid': user.uid,
                          'isGroupChat': false,
                          'profilePic': user.profile,
                        },
                      );
                    },
                  ),
                ),
              ),
           //   const Divider(),
            ],

            ...nonAppContacts.map(
                  (user) => Padding(
                padding: EdgeInsets.symmetric(vertical: listTilePadding / 2),
                child: ContactCard(
                  contactSource: user,
                  onTap: () => contactsVm.shareSms(user.phoneNumber),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
