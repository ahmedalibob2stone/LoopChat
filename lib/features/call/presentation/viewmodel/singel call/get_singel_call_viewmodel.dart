import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entites/singel call/single_call_entity.dart';
import '../../../domain/usecase/singel call/get_incoming_call_usecase.dart';



class getSingleCallState {
  final SingleCallEntity? activeCall;

  getSingleCallState({this.activeCall});

  getSingleCallState copyWith({SingleCallEntity? activeCall}) {
    return getSingleCallState(activeCall: activeCall ?? this.activeCall);
  }
}

class SingleCallListenerVM extends StateNotifier<getSingleCallState> {
  final GetIncomingCallUseCase getIncomingCallUseCase;
  final String currentUserId;
  Stream<SingleCallEntity?>? _incomingCallStream;

  SingleCallListenerVM({
    required this.getIncomingCallUseCase,
    required this.currentUserId,
  }) : super(getSingleCallState()) {
    _startListening();
  }

  void _startListening() {
    _incomingCallStream = getIncomingCallUseCase.call(currentUserId);
    _incomingCallStream!.listen((call) {
      state = state.copyWith(activeCall: call);
    });
  }
}
