import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';



import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../../../user/presentation/provider/repository/repository_provider.dart';
import '../../../../data/datasource/block/block_user_remote_datasorce.dart';
import '../../../../data/datasource/block/block_user_remote_datasorce_impl.dart';
import '../../../../data/repository/block/block_user_repository_impl.dart';
import '../../../../domain/repository/block/block_user_repository.dart';
import '../../../../domain/usecase/blocking/clear_massage_usecase.dart';
import '../datasorce/provider.dart';
import '../repository/provider.dart';



final clearMassageUseCaseProvider = Provider<ClearMessagesUseCase>((ref) {
  final repository = ref.watch(blockUserRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return ClearMessagesUseCase(repository,auth);
});

