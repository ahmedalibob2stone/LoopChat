import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repository/contact/group/chat_group_contact_repository_impl.dart';
import '../../../../domain/repository/contact/group/chat_group_contact_repository.dart';
import '../datasorce/chat_group_contact_datasorce_provider.dart';

final chatGroupContactRepositoryProvider = Provider<ChatGroupContactRepository>((ref) {
  final remoteDataSource = ref.watch(chatGroupContactRemoteDatasourceProvider);
  return ChatGroupContactRepositoryImpl(remoteDataSource: remoteDataSource);
});




