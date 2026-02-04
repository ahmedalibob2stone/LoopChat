import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../domain/entites/group call/group_call_entity.dart';
import '../../../domain/entites/singel call/single_call_entity.dart';
import '../../../domain/usecase/group call/delet_group_call_for_user.dart';
import '../../../domain/usecase/group call/get_all_group_calls.dart';
import '../../../domain/usecase/singel call/delete_call.dart';
import '../../../domain/usecase/singel call/get_all_single_calls.dart';
import '../../states/call history/call_history_state.dart';



class CallHistoryState {
  final List<SingleCallEntity> singleCalls;
  final List<GroupCallEntity> groupCalls;
  final List<CallDisplayModel> calls;

  final bool isLoading;
  final String? error;

  const CallHistoryState({
    this.singleCalls = const [],
    this.groupCalls = const [],
    this.calls = const [],
    this.isLoading = false,
    this.error,
  });

  CallHistoryState copyWith({
    List<SingleCallEntity>? singleCalls,
    List<GroupCallEntity>? groupCalls,
    List<CallDisplayModel>? calls,
    bool? isLoading,
    String? error,
  }) {
    return CallHistoryState(
      singleCalls: singleCalls ?? this.singleCalls,
      groupCalls: groupCalls ?? this.groupCalls,
      calls: calls ?? this.calls,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class CallHistoryViewModel extends StateNotifier<CallHistoryState> {
  final GetAllSingleCalls getAllCallsStreamUseCase;
  final DeleteSingleCall deleteCall;
  final GetAllGroupCalls getAllGroupCallsUseCase;
  final DeleteGroupCallForUserUseCase deleteGroupCallForUserUseCase;

  StreamSubscription<List<SingleCallEntity>>? _singleCallsSubscription;
  StreamSubscription<List<GroupCallEntity>>? _groupCallsSubscription;

  CallHistoryViewModel({
    required this.getAllCallsStreamUseCase,
    required this.deleteCall,
    required this.getAllGroupCallsUseCase,
    required this.deleteGroupCallForUserUseCase,
  }) : super(const CallHistoryState()) {
    _listenToSingleCalls();
    _listenToGroupCalls();
  }

  void _listenToSingleCalls() {
    state = state.copyWith(isLoading: true);
    _singleCallsSubscription = getAllCallsStreamUseCase.call().listen(
          (singleCalls) {
        _updateState(singleCalls: singleCalls);
        print('Single calls count: ${singleCalls.length}');
        _updateState(singleCalls: singleCalls);
      },
      onError: (e) =>
      state = state.copyWith(isLoading: false, error: e.toString()),
    );
  }

  void _listenToGroupCalls() {
    state = state.copyWith(isLoading: true);
    _groupCallsSubscription = getAllGroupCallsUseCase.call().listen(
          (groupCalls) {
        _updateState(groupCalls: groupCalls);
        print('Group calls count: ${groupCalls.length}');
        _updateState(groupCalls: groupCalls);

      },
      onError: (e) =>
      state = state.copyWith(isLoading: false, error: e.toString()),
    );
  }

  void _updateState({
    List<SingleCallEntity>? singleCalls,
    List<GroupCallEntity>? groupCalls,
  }) {
    final List<CallDisplayModel> current = List.from(state.calls);

    if (singleCalls != null) {
      current.removeWhere((call) => !call.isGroup);
      current.addAll(singleCalls.map((call) => CallDisplayModel(
        id: call.callId,
        name: call.receiverName,
        imageUrl: call.receiverPic,
        isVideo: call.isVideo,
        time: call.timestamp,
        isGroup: false,
        hasDialled: call.hasDialled,
        status: call.status,
        receiverId: call.receiverId,
        membersUid: [],
      )));
    }

    if (groupCalls != null) {
      current.removeWhere((call) => call.isGroup);
      current.addAll(groupCalls.map((group) => CallDisplayModel(
        id: group.callId,
        name: group.groupName,
        imageUrl: group.groupPic,
        isVideo: group.isVideo,
        time: group.timestamp,
        isGroup: true,
        hasDialled: group.hasDialled,
        status: group.status,
        receiverId: '',
        membersUid: group.membersUid,
      )));
    }

    current.sort((a, b) => b.time.compareTo(a.time));

    state = state.copyWith(isLoading: false, calls: current);
  }


  Future<void> removeSingleCall(String callId) async {
    try {
      await deleteCall.execute(callId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> removeGroupCall( String callId) async {
    try {
      await deleteGroupCallForUserUseCase.execute(

        callId: callId,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
  String formatDateTimeForUI(DateTime dateTime) {
    return DateTimeUtils.formatDateTime(dateTime);
  }

  @override
  void dispose() {
    _singleCallsSubscription?.cancel();
    _groupCallsSubscription?.cancel();
    super.dispose();
  }
}
