
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/get_user_by_id_usecase.dart';
import '../../../../profile/domain/usecase/blocking/is_blocked_users_usecase.dart';

class UserProfileState {
  final bool isLoading;
  final UserEntity? user;
  final String error;

  UserProfileState({
    required this.isLoading,
    required this.user,
    required this.error,
  });

  factory UserProfileState.initial() => UserProfileState(
    isLoading: false,
    user: null,
    error: '',
  );

  UserProfileState copyWith({
    bool? isLoading,
    UserEntity? user,
    String? error,
  }) {
    return UserProfileState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}


class UserProfileViewModel extends StateNotifier<UserProfileState> {
  final IsBlockedUsersUseCase _isBlockedUsersUseCase;
  final GetUserByIdUseCase _getUserByIdUseCase;
  final String currentUserId;

  UserProfileViewModel(
      this._isBlockedUsersUseCase,
      this._getUserByIdUseCase,
      this.currentUserId,
      ) : super(UserProfileState.initial());

  /// تحميل بيانات مستخدم مع التحقق من الحظر
  Future<void> loadUserProfile({
    required String otherUserId,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: '');

      // جلب بيانات المستخدم الآخر
      final user = await _getUserByIdUseCase(otherUserId).first;

      // ✅ التحقق من الحظر بالمنطق الجديد
      final blockedMap = await _isBlockedUsersUseCase.isBlocked(
        otherUserId: otherUserId,
      );

      final iBlocked = blockedMap['iBlocked'] ?? false;
      final heBlocked = blockedMap['heBlocked'] ?? false;

      // 🔹 إذا هو من حظرني → أخفي صورته
      // 🔹 إذا أنا من حظرته → أراه طبيعيًا
      final processedUser = heBlocked ? user.copyWith(profile: '') : user;

      state = state.copyWith(
        user: processedUser,
        isLoading: false,
        error: '',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearState() {
    state = UserProfileState.initial();
  }
}

