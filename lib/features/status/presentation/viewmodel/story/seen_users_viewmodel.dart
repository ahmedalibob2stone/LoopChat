import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../user/domain/entities/user_entity.dart';
import '../../../../user/domain/usecases/get_user_by_id_usecase.dart';


typedef SeenUsersState = AsyncValue<Map<String, UserEntity?>>;

class SeenUsersViewModel extends StateNotifier<SeenUsersState> {
  final GetUserByIdUseCase getUserByIdUseCase;

  final Map<String, StreamSubscription<UserEntity>> _subscriptions = {};

  SeenUsersViewModel(this.getUserByIdUseCase)
      : super(const AsyncValue.data({}));

  void watchSeenUsers(List<String> seenUids) {
    _clearAllSubscriptions();

    state = const AsyncValue.loading();

    state = const AsyncValue.data({});

    for (final uid in seenUids) {
      final stream = getUserByIdUseCase(uid);

      final sub = stream.listen((user) {
        final current = Map<String, UserEntity?>.from(state.value ?? {});
        current[uid] = user;

        state = AsyncValue.data(current);
      }, onError: (error) {
        state = AsyncValue.error(error, StackTrace.current);
      });

      _subscriptions[uid] = sub;
    }
  }

  void _clearAllSubscriptions() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  @override
  void dispose() {
    _clearAllSubscriptions();
    super.dispose();
  }
}
