
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repository/contact/user/chat_user_contact_repository_impl.dart';
import '../../../../domain/repository/contact/user/chat_user_contact_repository.dart';
import '../datasorce/chat_user_contact_datasorce_provider.dart';

final chatUserContactRepositoryProvider = Provider<ChatUserContactRepository>((ref) {
  final remoteDataSource = ref.watch(chatUserContactRemoteDataSourceProvider);
  return ChatUserContactRepositoryImpl(remoteDataSource: remoteDataSource);
});
