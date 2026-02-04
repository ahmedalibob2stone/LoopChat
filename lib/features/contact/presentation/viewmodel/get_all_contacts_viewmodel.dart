import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/core/utilities/network/check_internet.dart';
import '../../../profile/domain/usecase/blocking/is_blocked_users_usecase.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../core/utilities/share_sms_link.dart';
import '../../domain/usecase/get_all_contacts.dart';
import '../state/get_all_contacts_state.dart';


class GetAllContactsViewModel extends StateNotifier<GetAllContactsState> {
  final GetAllContactsUseCase getAllContactsUseCase;
  final String currentUserPhone;
  final String currentUserCountry;
  final IsBlockedUsersUseCase isBlockedUsersUseCase;
  final String currentUerUid;
  GetAllContactsViewModel({
    required this.currentUerUid,
    required this.isBlockedUsersUseCase,
    required this.getAllContactsUseCase,
    required this.currentUserPhone,
    required this.currentUserCountry,
  }) : super(GetAllContactsState.initial()) {
    loadAppContacts();
  }
  ShareSmsLink shareSmsLink=ShareSmsLink();
  final CheckInternetConnection checkInternetConnection=CheckInternetConnection();
  Future<void> loadAppContacts() async {
    if (!mounted) return;
    state = state.copyWith(status: ContactsLoadStatus.loading, errorMessage: null);

    try {
      final localData = await getAllContactsUseCase.call(
        currentUserPhone: currentUserPhone,
        currentUserCountry: currentUserCountry,
      );

      if (!mounted) return;

      final appContacts = localData['appContacts'] ?? [];
      final nonAppContacts = localData['nonAppContacts'] ?? [];

      List<UserEntity> processedContacts = [];

      for (var contact in appContacts) {
        final blockedMap = await isBlockedUsersUseCase.isBlocked(
          otherUserId: contact.uid,
        );

        final iBlocked = blockedMap['iBlocked'] ?? false;
        final heBlocked = blockedMap['heBlocked'] ?? false;

        if (iBlocked) {
          processedContacts.add(contact);
        }
        else if (heBlocked) {
          processedContacts.add(contact.copyWith(profile: ''));
        } else {
          processedContacts.add(contact);
        }
      }

      if (!mounted) return;
      state = state.copyWith(
        status: ContactsLoadStatus.loaded,
        appContacts: processedContacts,
        nonAppContacts: nonAppContacts,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        status: ContactsLoadStatus.error,
        errorMessage: " error occurred while loading contacts: $e",
      );
    }
  }

  Future<void> refreshContacts({required void Function(String) showMessage}) async {
    state = state.copyWith(status: ContactsLoadStatus.loading, errorMessage: null);

    try {
      final localData = await getAllContactsUseCase.call(
        currentUserPhone: currentUserPhone,
        currentUserCountry: currentUserCountry,
      );

      final nonAppContacts = localData['nonAppContacts'] ?? [];

      final connected = await checkInternetConnection.checkInternet();

      final appContacts = connected
          ? (localData['appContacts'] ?? [])
          : state.appContacts;

      if (!connected) {
        showMessage("No internet connection.");
      }

      state = state.copyWith(
        status: ContactsLoadStatus.loaded,
        appContacts: appContacts,
        nonAppContacts: nonAppContacts,
      );
    } catch (e) {
      state = state.copyWith(
        status: ContactsLoadStatus.error,
        errorMessage: " error occurred: $e",
      );
    }
  }
  void shareSms(String phoneNumber){
    shareSmsLink.shareSmsLink(phoneNumber);
}
  List<UserEntity> get filteredAppContacts {
    final list = state.appContacts;

    return list
        .where((c) => c.name.isNotEmpty)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<UserEntity> get filteredNonAppContacts {
    final list = state.nonAppContacts;

    return list
        .where((c) => c.phoneNumber.isNotEmpty)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }


}
