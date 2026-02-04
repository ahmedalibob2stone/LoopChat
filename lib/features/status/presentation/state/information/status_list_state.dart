import '../../../domain/entities/status_entity.dart';

class StatusListState {
  final bool isLoading;
  final List<StatusEntity> myStatuses;
  final List<StatusEntity> friendsStatuses;
  final Map<String, List<bool>> seenStatusMap;
  final bool hasMyStatus;
  final String? error;

  StatusListState({
    this.isLoading = false,
    List<StatusEntity>? myStatuses,
    List<StatusEntity>? friendsStatuses,
    this.seenStatusMap = const {},
    this.hasMyStatus = false,
    this.error,
  })  : myStatuses = myStatuses ?? [],
        friendsStatuses = friendsStatuses ?? [];

  StatusListState copyWith({
    bool? isLoading,
    List<StatusEntity>? myStatuses,
    List<StatusEntity>? friendsStatuses,
    Map<String, List<bool>>? seenStatusMap,
    bool? hasMyStatus,
    String? error,
  }) {
    return StatusListState(
      isLoading: isLoading ?? this.isLoading,
      myStatuses: myStatuses ?? this.myStatuses,
      friendsStatuses: friendsStatuses ?? this.friendsStatuses,
      seenStatusMap: seenStatusMap ?? this.seenStatusMap,
      hasMyStatus: hasMyStatus ?? this.hasMyStatus,
      error: error,
    );
  }
}
