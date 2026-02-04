

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../viewmodel/call history/call_history_viewmodel.dart';
import '../group call/usecase/provider.dart';
import '../singel call/usecase/providers.dart';
final callHistoryViewModelProvider = StateNotifierProvider<CallHistoryViewModel, CallHistoryState>(
      (ref) {
    final getAllCallsStreamUseCase = ref.read(getAllSingleCallsProvider);
    final deleteCallUseCase = ref.read(deleteSingleCallProvider);
    final getAllGroupCallsUseCase = ref.read(getAllGroupCallsProvider);
  final deleteGroupCallForUserUseCase=ref.read(deleteGroupCallForUserUseCasProvider);
    return CallHistoryViewModel(
      getAllCallsStreamUseCase: getAllCallsStreamUseCase,
      deleteCall: deleteCallUseCase,
      getAllGroupCallsUseCase: getAllGroupCallsUseCase, deleteGroupCallForUserUseCase:deleteGroupCallForUserUseCase,
    );
  },
);
