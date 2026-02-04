

import 'package:firebase_auth/firebase_auth.dart';

import '../../entites/group call/group_call_entity.dart';
import '../../repository/call_repository.dart';

class GetAllGroupCalls {
  final CallRepository repository;

  GetAllGroupCalls(this.repository);

  Stream<List<GroupCallEntity>> call() {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;


    return repository.getAllGroupCalls(currentUserId);
  }
}
