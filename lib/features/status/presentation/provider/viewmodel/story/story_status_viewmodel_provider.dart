
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../../user/presentation/provider/usecases/user_usecase_provider.dart';
import '../../../state/story/story_status_state.dart';
import '../../../viewmodel/story/story_status_viewmodel.dart';
import '../../usecases/delet_statuses_usecase_provider.dart';
import '../../usecases/mark_status_as_seen_usecase.provider.dart';


final storyViewModelProvider =
StateNotifierProvider<StoryViewModel, StoryState>((ref) {
  final getUserById = ref.read(getUserByIdUseCaseProvider);
  final markAsSeenUseCase = ref.read(markStatusAsSeenUseCaseProvider);
  final deleteStatusUseCase = ref.read(deleteStatusUseCaseProvider);

  final currentUserUid = ref
      .read(currentUserStreamProvider)
      .asData
      ?.value
      ?.uid ?? '';
  return StoryViewModel(getUserById,currentUserUid,markAsSeenUseCase,deleteStatusUseCase);
});
