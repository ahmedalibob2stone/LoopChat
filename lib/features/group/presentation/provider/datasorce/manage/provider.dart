
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/services/firebase_storage_provider.dart';
import '../../../../data/datasource/manage_group_remote_datasource.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});
final manageMembersRemoteDataSourceProvider =
Provider<ManageMembersRemoteDataSource>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final storage = ref.read(FirebaseStorageRepositoryProvider);

  return ManageMembersRemoteDataSource(
    fire: firestore,
    storageRepository: storage,
  );
});