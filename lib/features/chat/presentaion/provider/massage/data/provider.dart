import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/services/firebase_storage_provider.dart';
import '../../../../data/datasorce/massage/chat_massage_remote_datasource.dart';
import '../../../../data/repository/massage/chat_message_repository_impl.dart';
import '../../../../domain/repository/massage/chat_message_repository.dart';
final chatRemoteDataSourceProvider = Provider<ChatMessageRemoteDataSource>((ref) {
  final firestore = FirebaseFirestore.instance;
  final storageRepo = ref.read(FirebaseStorageRepositoryProvider);
  return ChatMessageRemoteDataSource(fire: firestore,  storage: storageRepo);
});
final chatMessageRepositoryProvider = Provider<IChatMessageRepository>((ref) {
  final remoteDataSource = ref.watch(chatRemoteDataSourceProvider);
  return ChatMessageRepositoryImpl(remoteDataSource: remoteDataSource);
});