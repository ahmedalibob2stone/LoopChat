import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/services/firebase_storage_provider.dart';
import '../../../data/datasources/user_remote_data_source.dart';

final userRemoteDataSourceProvider = Provider<UserRemoteDataSource>((ref) {
  final storageRepo = ref.read(FirebaseStorageRepositoryProvider);
  return UserRemoteDataSource(
    firestore: FirebaseFirestore.instance,
    storageRepository: storageRepo,
  );
});