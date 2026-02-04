class ChatLockState {
  final bool isLocked;
  final bool isAuthenticating;
  final String? errorMessage;
  final String? successMessage;
  final bool isLoading;

  ChatLockState({
    required this.isLocked,
    this.isAuthenticating = false,
    this.errorMessage,
    this.successMessage,
    required this.isLoading,

  });

  ChatLockState copyWith({
    bool? isLocked,
    bool? isAuthenticating,
    String? errorMessage,
    String? successMessage,
    bool? isLoading,

  }) {
    return ChatLockState(
      isLocked: isLocked ?? this.isLocked,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      errorMessage: errorMessage,
      successMessage: successMessage,
      isLoading: isLoading ?? this.isLoading,

    );
  }
}
