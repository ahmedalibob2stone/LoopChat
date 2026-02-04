import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/usecase/singel call/accept_call_usecase.dart';
import '../../../../domain/usecase/singel call/cancel_call_usecase.dart';
import '../../../../domain/usecase/singel call/create_single_call.dart';
import '../../../../domain/usecase/singel call/decline_call_usecase.dart';
import '../../../../domain/usecase/singel call/delete_call.dart';
import '../../../../domain/usecase/singel call/get_all_single_calls.dart';
import '../../../../domain/usecase/singel call/get_incoming_call_usecase.dart';
import '../../agora/repository/provider.dart';
import '../../repository/provider.dart';

final createSingleCallUseCaseProvider = Provider<CreateSingleCall>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  final repo = ref.read(agoraRepositoryProvider);

  return CreateSingleCall(repository,repo);
});

final deleteSingleCallProvider = Provider<DeleteSingleCall>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return DeleteSingleCall(repository);
});




final acceptCallUseCaseProvider = Provider<AcceptCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return AcceptCallUseCase(repository);
});
final cancelCallUseCaseProvider = Provider<CancelCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return CancelCallUseCase(repository);
});
//GetIncomingCallUseCase
final getIncomingCallUseCaseProvider = Provider<GetIncomingCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return GetIncomingCallUseCase(repository);
});

final DeclineCallUseCaseProvider = Provider<DeclineCallUseCase>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return DeclineCallUseCase(repository);
});
final getAllSingleCallsProvider = Provider<GetAllSingleCalls>((ref) {
  final repository = ref.watch(callRepositoryProvider);
  return GetAllSingleCalls(repository);
});
