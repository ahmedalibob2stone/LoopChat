

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/services/firebase_storage_provider.dart';
import '../../../../data/datasource/group_info_remote_datasource.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});
final groupInfoRemoteDataSourceProvider =
Provider<GroupInfoRemoteDataSource>((ref) {
  final firestore = ref.watch(firestoreProvider);

  return GroupInfoRemoteDataSource(
    fire: firestore,
      storageRepository: ref.read(FirebaseStorageRepositoryProvider),);
});