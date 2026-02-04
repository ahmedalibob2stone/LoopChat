class UserStatusState {
  final bool isOnline;
  final String lastSeen;
  final bool isLoading;
  final String? error;
  final bool isBlocked;
  const UserStatusState({
    this.isOnline = false,
    this.lastSeen = '',
    this.isLoading = false,
    this.error,
    this.isBlocked = false,
  });

  UserStatusState copyWith({
    bool? isOnline,
    String? lastSeen,
    bool? isLoading,
    String? error,
    bool? isBlocked,
  }) {
    return UserStatusState(
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}