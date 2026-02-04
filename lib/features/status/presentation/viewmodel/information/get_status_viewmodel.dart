import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/status_entity.dart';
import '../../../domain/usecases/get_statuses_usecase.dart';
import '../../state/information/status_list_state.dart';


class StatusListViewModel extends StateNotifier<StatusListState> {
  final GetStatusesUseCase getUseCase;
  final String currentUserId;
  late final StreamSubscription<List<StatusEntity>> _subscription;

  StatusListViewModel({
    required this.getUseCase,
    required this.currentUserId,
  }) : super(StatusListState(isLoading: true)) {
    _subscription = getUseCase().listen(
      _onStatusesUpdated,
      onError: (e) {
        state = state.copyWith(
          isLoading: false,
          error: e.toString(),
        );
      },
    );
  }

  void _onStatusesUpdated(List<StatusEntity> statuses) {
    final visibleStatuses = statuses.where((s) {
      return s.whoCanSee.contains(currentUserId);
    }).toList();

    final myStatuses = visibleStatuses.where((s) => s.uid == currentUserId).toList();

    final Map<String, StatusEntity> friendMap = {};
    for (var status in visibleStatuses) {
      if (status.uid != currentUserId) {
        if (!friendMap.containsKey(status.uid) ||
            status.createdAt.isAfter(friendMap[status.uid]!.createdAt)) {
          friendMap[status.uid] = status;
        }
      }
    }

    final friendsStatuses =
    friendMap.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final Map<String, List<bool>> seenStatusMap = {};
    for (final st in friendsStatuses) {
      seenStatusMap[st.uid] = List<bool>.generate(
        st.photoUrls.length,
            (index) {
          final key = st.photoUrls[index];
          final seenUsers = st.seenBy[key] ?? [];
          return seenUsers.contains(currentUserId);
        },
      );
    }

    state = state.copyWith(
      isLoading: false,
      myStatuses: myStatuses,
      friendsStatuses: friendsStatuses,
      seenStatusMap: seenStatusMap,
      hasMyStatus: myStatuses.isNotEmpty,
      error: null,
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
