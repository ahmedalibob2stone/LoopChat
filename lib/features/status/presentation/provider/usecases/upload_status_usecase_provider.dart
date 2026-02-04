import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../../user/presentation/provider/repository/repository_provider.dart';
import '../../../domain/usecases/upload_status_usecase.dart';
import '../data/provider.dart';

final uploadStatusUseCaseProvider = Provider<UploadStatusUseCase>((ref) {
  final repo = ref.read(statusRepositoryImplProvider);
  final authuser = ref.read(authUserRepositoryProvider);

  return UploadStatusUseCase(repo,authuser);
});
