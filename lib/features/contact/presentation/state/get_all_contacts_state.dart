
import '../../../user/domain/entities/user_entity.dart';

enum ContactsLoadStatus { initial, loading, loaded, error }

class GetAllContactsState {
  final ContactsLoadStatus status;
  final List<UserEntity> appContacts;
  final List<UserEntity> nonAppContacts;
  final String? errorMessage;

  GetAllContactsState({
    required this.status,
    this.appContacts = const [],
    this.nonAppContacts = const [],
    this.errorMessage,
  });

  factory GetAllContactsState.initial() =>
      GetAllContactsState(status: ContactsLoadStatus.initial);

  GetAllContactsState copyWith({
    ContactsLoadStatus? status,
    List<UserEntity>? appContacts,
    List<UserEntity>? nonAppContacts,
    String? errorMessage,
  }) {
    return GetAllContactsState(
      status: status ?? this.status,
      appContacts: appContacts ?? this.appContacts,
      nonAppContacts: nonAppContacts ?? this.nonAppContacts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}