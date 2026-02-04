
import 'package:firebase_auth/firebase_auth.dart';

import '../../repository/call_repository.dart';

class DeleteSingleCall {
  final CallRepository repository;

  DeleteSingleCall(this.repository);

  Future<void> execute(String callId) async {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return await repository.deleteSingleCall(callId, currentUserId);
  }
}
