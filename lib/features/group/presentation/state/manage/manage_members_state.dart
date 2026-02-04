import 'dart:io';

import '../../../../user/domain/entities/user_entity.dart';
import '../../../domain/entities/group_entity.dart';

class MangeMembersState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final GroupEntity? group;

  final Set<int> selectedContactsIndex;
  final File? selectedImage;
  final List<UserEntity> selectedContacts;

  const MangeMembersState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.group,

    this.selectedContactsIndex = const {},
    this.selectedImage,
    this.selectedContacts = const [],
  });

  MangeMembersState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    GroupEntity? group,

    Set<int>? selectedContactsIndex,
    File? selectedImage,
    List<UserEntity>? selectedContacts,
  }) {
    return MangeMembersState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
      group: group ?? this.group,

      selectedContactsIndex: selectedContactsIndex ?? this.selectedContactsIndex,
      selectedImage: selectedImage ?? this.selectedImage,
      selectedContacts: selectedContacts ?? this.selectedContacts,
    );
  }
}
