import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/usecase/group call/accept_group_call_usecase.dart';
import '../../../../domain/usecase/group call/cancel_group_call_usecase.dart';
import '../../../../domain/usecase/group call/create_group_call.dart';
import '../../../../domain/usecase/group call/decline_group_call_usecase.dart';
import '../../../../domain/usecase/group call/delet_group_call_for_user.dart';
import '../../../../domain/usecase/group call/get_all_group_calls.dart';
import '../../../../domain/usecase/group call/get_incoming_group_call_usecase.dart';
import '../../agora/repository/provider.dart';
import '../../repository/provider.dart';

final createGroupCallUseCaseProvider = Provider<CreateGroupCall>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  final repo = ref.read(agoraRepositoryProvider);

  return CreateGroupCall(repository,repo);
});

final acceptGroupCallUseCaseProvider = Provider<AcceptGroupCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return AcceptGroupCallUseCase(repository);
});

final declineGroupCallUseCaseProvider = Provider<DeclineGroupCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return DeclineGroupCallUseCase(repository);
});
final updateGroupCallUseCaseProvider = Provider<UpdateGroupCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return UpdateGroupCallUseCase(repository);
});

final getIncomingGroupCallUseCaseProvider = Provider<GetIncomingGroupCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return GetIncomingGroupCallUseCase(repository);
});
//GetAllGroupCalls
final getAllGroupCallsProvider = Provider<GetAllGroupCalls>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return GetAllGroupCalls(repository);
});
final deleteGroupCallForUserUseCasProvider= Provider<DeleteGroupCallForUserUseCase>((ref){
    final repository = ref.watch(callRepositoryProvider);
return DeleteGroupCallForUserUseCase(repository);

});