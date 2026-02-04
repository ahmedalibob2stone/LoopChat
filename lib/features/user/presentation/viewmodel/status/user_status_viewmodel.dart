import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../profile/domain/usecase/blocking/is_blocked_users_usecase.dart';
import '../../../core/utilities/format_time_lastseen.dart';
import '../../../domain/usecases/status/get_user_last_seen_usecase.dart';
import '../../../domain/usecases/status/get_user_online_status_usecase.dart';
import '../../../domain/usecases/status/update_user_status_usecase.dart';
import '../../state/status/user_status_state.dart';



class UserStatusViewModel extends StateNotifier<UserStatusState> {
  final UpdateUserusUseCase updateStatusUseCase;
  final GetUserLastSeenUseCase getLastSeenUseCase;
  final GetUserOnlineStatusUseCase getOnlineStatusUseCase;
  final IsBlockedUsersUseCase isBlockedUsersUseCase;
  final String currentUserId;

  StreamSubscription<String>? _lastSeenSubscription;
  StreamSubscription<bool>? _onlineStatusSubscription;

  UserStatusViewModel({
    required this.currentUserId,
    required this.updateStatusUseCase,
    required this.getLastSeenUseCase,
    required this.getOnlineStatusUseCase,
    required this.isBlockedUsersUseCase,
  }) : super(const UserStatusState());

  FormatTimeLastSeen _formatTimeLastSeen=FormatTimeLastSeen();
  Future<void> updateStatus(bool isOnline) async {
    try {
      state = state.copyWith(isLoading: true);
      await updateStatusUseCase.call(isOnline: isOnline);
      state = state.copyWith(isOnline: isOnline, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void subscribeLastSeen(String userId) async {
    _lastSeenSubscription?.cancel();

    final blockedMap = await isBlockedUsersUseCase.isBlocked(
      otherUserId: userId,
    );

    final iBlocked = blockedMap['iBlocked'] ?? false;
    final heBlocked = blockedMap['heBlocked'] ?? false;

    state = state.copyWith(isBlocked: heBlocked);

    if (heBlocked) {
      state = state.copyWith(lastSeen: '');
      return;
    }

    _lastSeenSubscription = getLastSeenUseCase.call(userId).listen(
          (lastSeen) {
        final formatted = _formatTimeLastSeen.formatLastSeen(lastSeen);
        state = state.copyWith(lastSeen: formatted);
      },
      onError: (e) => state = state.copyWith(error: e.toString()),
    );
  }

  void subscribeOnlineStatus(String userId) async {
    _onlineStatusSubscription?.cancel();

    final blockedMap = await isBlockedUsersUseCase.isBlocked(
      otherUserId: userId,
    );

    final iBlocked = blockedMap['iBlocked'] ?? false;
    final heBlocked = blockedMap['heBlocked'] ?? false;

    state = state.copyWith(isBlocked: heBlocked);

    if (heBlocked) {
      state = state.copyWith(isOnline: false);
      return;
    }

    _onlineStatusSubscription = getOnlineStatusUseCase.call(userId).listen(
          (isOnline) {
        state = state.copyWith(isOnline: isOnline);
      },
      onError: (e) => state = state.copyWith(error: e.toString()),
    );
  }
  @override
  void dispose() {
    _lastSeenSubscription?.cancel();
    _onlineStatusSubscription?.cancel();
    super.dispose();
  }
}
