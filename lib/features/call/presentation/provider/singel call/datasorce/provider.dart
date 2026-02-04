import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasorce/singel call/singel_call_remote_datasorce.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final singelCallRemoteDataSourceProvider = Provider<SingelCallRemoteDataSource>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return SingelCallRemoteDataSource(firestore);
});
