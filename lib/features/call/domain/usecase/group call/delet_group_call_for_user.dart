import 'package:firebase_auth/firebase_auth.dart';

import '../../repository/call_repository.dart';

class DeleteGroupCallForUserUseCase {
  final CallRepository repository;

  DeleteGroupCallForUserUseCase(this.repository);

  Future<void> execute({required String callId}) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    await repository.deleteGroupCallForUser(  userId: currentUserId, callId: callId);
  }
}
