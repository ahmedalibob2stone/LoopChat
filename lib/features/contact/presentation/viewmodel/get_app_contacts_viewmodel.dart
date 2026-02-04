import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../../profile/domain/usecase/blocking/is_blocked_users_usecase.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../domain/usecase/get_app_contacts.dart';
import '../state/get_app_contacts_state.dart';



class GetAppContactsViewModel extends StateNotifier<GetAppContactsState> {
  final GetAppContactsUseCase getAppContactsUseCase;
  final String currentUserPhone;
  final IsBlockedUsersUseCase isBlockedUsersUseCase;
  final String currentUserUid;

  GetAppContactsViewModel({
    required this.currentUserUid,
    required this.isBlockedUsersUseCase,
    required this.getAppContactsUseCase,
    required this.currentUserPhone,
  })  : super(GetAppContactsState.initial()) {
    _init();
  }

  Future<void> _init() async {
    await loadAppContacts();
  }
  Future<void> loadAppContacts() async {
    if (!mounted) return;
    state = state.copyWith(status: ContactsStatus.loading, errorMessage: null);
    try {
      final contacts = await getAppContactsUseCase();

      if (!mounted) return;

      contacts.removeWhere((c) => c.phoneNumber == currentUserPhone);
      List<UserEntity> processedContacts = [];
      for (var contact in contacts) {
        Map<String, bool> blocked = await isBlockedUsersUseCase.isBlocked(
          otherUserId: contact.uid,
        );

        final iBlocked = blocked['iBlocked'] ?? false;
        final heBlocked = blocked['heBlocked'] ?? false;

        if (iBlocked) {
          processedContacts.add(contact);
        }
        else if (heBlocked) {
          processedContacts.add(contact.copyWith(profile: ''));
        } else {
          processedContacts.add(contact);
        }
      }

      state = state.copyWith(
        contacts: processedContacts,
        status: ContactsStatus.loaded,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        status: ContactsStatus.error,
        errorMessage: 'Internet connection failed. Please try again.',
      );
    }
  }


  /// اختيار أو إلغاء اختيار جهة اتصال
  void toggleSelectContact(int index, Contact contact) {
    final selectedIndexes = [...state.selectedContactsIndex];
    final selectedContacts = [...state.selectedGroupContacts];

    if (selectedIndexes.contains(index)) {
      // إزالة
      selectedIndexes.remove(index);
      selectedContacts.removeWhere((c) => c.id == contact.id);

    } else {
      // إضافة
      selectedIndexes.add(index);
      selectedContacts.add(contact);
    }

    state = state.copyWith(
      selectedContactsIndex: selectedIndexes,
      selectedGroupContacts: selectedContacts,
    );
  }

}
