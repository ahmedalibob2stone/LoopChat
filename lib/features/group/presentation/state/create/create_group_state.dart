import '../../../../user/domain/entities/user_entity.dart';

class GroupState {
  final bool isLoading;
  final bool isSuccess;
  final String? isError;
  final String? message;

  final bool isImageLoading;
  final String? imageError;
  final bool isNextLoading;
  final String? imageUrl;
  final String? localImagePath;

  final List<UserEntity> selectedContacts;
  final Set<int> selectedContactsIndex;

  const GroupState({
    this.isLoading = false,
    this.isSuccess = false,
    this.isError,
    this.message,
    this.isImageLoading = false,
    this.imageError,
    this.isNextLoading = false,
    this.imageUrl,
    this.localImagePath,
    this.selectedContacts = const [],
    this.selectedContactsIndex = const {},
  });

  GroupState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? isError,
    String? message,
    bool? isImageLoading,
    String? imageError,
    bool? isNextLoading,
    String? imageUrl,
    String? localImagePath,
    List<UserEntity>? selectedContacts,
    Set<int>? selectedContactsIndex,
  }) {
    return GroupState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      isError: isError ?? this.isError,
      message: message ?? this.message,
      isImageLoading: isImageLoading ?? this.isImageLoading,
      imageError: imageError ?? this.imageError,
      isNextLoading: isNextLoading ?? this.isNextLoading,
      imageUrl: imageUrl ?? this.imageUrl,
      localImagePath: localImagePath ?? this.localImagePath,
      selectedContacts: selectedContacts ?? this.selectedContacts,
      selectedContactsIndex: selectedContactsIndex ?? this.selectedContactsIndex,
    );
  }
}
