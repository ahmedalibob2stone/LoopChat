import '../../../domain/entities/user_entity.dart';

class UserInfoState {
  final UserEntity? user;
  final bool isLoading;
  final String? nameError;
  final String? statusError;
  final String? imageError;
  final bool isNextLoading;
  final bool isImageLoading;
  final bool isSavingName;
  final bool isSavingStatus;
  final String? successFullMassage;


  const UserInfoState({
    this.user,
    this.isLoading = false,
    this.nameError,
    this.statusError,
    this.imageError,
    this.isImageLoading =false,
    this.isNextLoading =false,
    this.isSavingName=false,
    this.isSavingStatus=false,
    this.successFullMassage,

  });

  UserInfoState copyWith({
    UserEntity? user,
    bool? isLoading,
    String? nameError,
    String? statusError,
    String? imageError,
    bool? isImageLoading,
    bool? isNextLoading,
    bool? isSavingName,
    bool? isSavingStatus,
    String? successFullMassage,

  }) {
    return UserInfoState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      nameError: nameError,
      statusError: statusError,
      imageError: imageError,
      isImageLoading: isImageLoading ?? this.isImageLoading,
      isNextLoading: isNextLoading ?? this.isNextLoading,
      isSavingName: isSavingName ?? this.isSavingName,
      isSavingStatus: isSavingStatus ?? this.isSavingStatus,
      successFullMassage: successFullMassage ?? this.successFullMassage,

    );
  }
}
