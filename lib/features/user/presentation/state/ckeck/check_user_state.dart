import '../../../domain/entities/user_entity.dart';

class CheckUserState {
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final UserEntity? user;

  const CheckUserState({
    required this.isLoading,
    required this.isSuccess,
    this.errorMessage,
    this.user,
  });

  factory CheckUserState.initial() {
    return const CheckUserState(
      isLoading: true,
      isSuccess: false,
      errorMessage: null,
      user: null,
    );
  }

  CheckUserState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    UserEntity? user,
  }) {
    return CheckUserState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
      user: user ?? this.user,
    );
  }
}
