
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasorce/group call/group_call_remote_datasorce.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final groupCallRemoteDataSourceProvider = Provider<GroupCallRemoteDataSource>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return GroupCallRemoteDataSource(firestore);
});
