import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../contact/presentation/provider/vm/get_all_app_contacts_viewmodel_provider.dart.dart';
import '../../../../../../contact/presentation/state/get_all_contacts_state.dart';


class ContactsCountWidget extends ConsumerWidget {
  const ContactsCountWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsState = ref.watch(contactsControllerProvider);

    switch (contactsState.status) {
      case ContactsLoadStatus.loading:
        return Text(
          'Counting...',
          style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.03),
        );
      case ContactsLoadStatus.loaded:
        return Text(
          "${contactsState.appContacts.length} contact${contactsState.appContacts.length == 1 ? '' : 's'} on LoopChat",
          style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.03,color:Colors.white,
          ),
        );

      case ContactsLoadStatus.error:
        return Text(
          'Error: ${contactsState.errorMessage}',
          style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.03),
        );
      default:
        return  Container(child:Text("bob"));
    }
  }
}
