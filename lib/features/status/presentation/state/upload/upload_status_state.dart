class UploadStatusState {
  final bool isLoading;
  final bool success;
  final String? error;
  final String? message;
 final bool isShowEmoji;
  const UploadStatusState({
    this.isLoading = false,
    this.success = false,
    this.error,
    this.message,
    this.isShowEmoji = false,

  });

  UploadStatusState copyWith({
    bool? isLoading,
    bool? success,
    String? error,
    String? message,
    bool? isShowEmoji,

  }) {
    return UploadStatusState(
      isLoading: isLoading ?? this.isLoading,
      success: success ?? this.success,
      error: error,
      message: message ?? this.message,
      isShowEmoji: isShowEmoji ?? this.isShowEmoji,

    );
  }

  factory UploadStatusState.initial() => const UploadStatusState();
}
