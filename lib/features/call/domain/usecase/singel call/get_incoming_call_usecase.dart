import '../../entites/singel call/single_call_entity.dart';
import '../../repository/call_repository.dart';


  class GetIncomingCallUseCase {
    final CallRepository repository;

    GetIncomingCallUseCase(this.repository);

    Stream<SingleCallEntity?> call(String currentUserId) {
      return repository.getIncomingCall(currentUserId);
    }
  }
