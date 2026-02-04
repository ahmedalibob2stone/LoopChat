import 'package:firebase_auth/firebase_auth.dart';

import '../../entites/singel call/single_call_entity.dart';
import '../../repository/call_repository.dart';


class GetAllSingleCalls {
  final CallRepository repository;

  GetAllSingleCalls(this.repository);

  Stream<List<SingleCallEntity>> call() {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return repository.getAllSingleCalls(currentUserId);
  }
}
