import 'package:flutter_contacts/contact.dart';

import '../../../user/domain/entities/user_entity.dart';

enum ContactsStatus { initial, loading, loaded, error, noInternet }

class GetAppContactsState {
  final ContactsStatus status;
  final List<UserEntity> contacts;
  final List<int> selectedContactsIndex;
  final List<Contact> selectedGroupContacts;
  final String? errorMessage;

  GetAppContactsState({
    required this.status,
    required this.contacts,
    required this.selectedContactsIndex,
    required this.selectedGroupContacts,
    this.errorMessage,
  });

  factory GetAppContactsState.initial() => GetAppContactsState(
    status: ContactsStatus.initial,
    contacts: [],
    selectedContactsIndex: [],
    selectedGroupContacts: [],
    errorMessage: null,
  );

  GetAppContactsState copyWith({
    ContactsStatus? status,
    List<UserEntity>? contacts,
    List<int>? selectedContactsIndex,
    List<Contact>? selectedGroupContacts,
    String? errorMessage,
  }) {
    return GetAppContactsState(
      status: status ?? this.status,
      contacts: contacts ?? this.contacts,
      selectedContactsIndex: selectedContactsIndex ?? this.selectedContactsIndex,
      selectedGroupContacts: selectedGroupContacts ?? this.selectedGroupContacts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}