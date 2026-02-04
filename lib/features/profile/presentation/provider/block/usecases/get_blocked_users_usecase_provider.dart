import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../../../user/presentation/provider/repository/repository_provider.dart';
import '../../../../data/datasource/block/block_user_remote_datasorce.dart';
import '../../../../data/datasource/block/block_user_remote_datasorce_impl.dart';
import '../../../../data/repository/block/block_user_repository_impl.dart';
import '../../../../domain/repository/block/block_user_repository.dart';
import '../../../../domain/usecase/blocking/get_blocked_users_usecase.dart';
import '../repository/provider.dart';


final getBlockedUsersUseCaseProvider = Provider<GetBlockedUsersUseCase>((ref) {
  final repo = ref.read(blockUserRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);
  return GetBlockedUsersUseCase(
    blockRepository: repo,
 authRepository: auth,
  );
});
