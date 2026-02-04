import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/user_provider.dart';
import '../../../state/upload/upload_status_state.dart';
import '../../../viewmodel/upload/upload_status_viewmodel.dart';
import '../../usecases/upload_status_usecase_provider.dart';


final uploadStatusViewModelProvider =
StateNotifierProvider<UploadStatusViewModel, UploadStatusState>((ref) {
  final currentUser = ref.read(cachedCurrentUserProvider);

  return UploadStatusViewModel(
    uploadStatusUseCase: ref.read(uploadStatusUseCaseProvider), currentUser:currentUser,
  );
});
