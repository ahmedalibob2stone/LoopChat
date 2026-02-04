import 'dart:io';

class UpdateGroupInfoState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;
  final String? successMessage;
  final File? selectedImage;

  const UpdateGroupInfoState({
    this.isLoading = false,
    this.isSuccess = false,
    this.error,
    this.successMessage,
    this.selectedImage,
  });

  UpdateGroupInfoState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
    String? successMessage,
    File? selectedImage,
  }) {
    return UpdateGroupInfoState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
      selectedImage: selectedImage ?? this.selectedImage,
    );
  }
}
