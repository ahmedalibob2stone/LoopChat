
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../state/information/status_list_state.dart';
import '../../../viewmodel/information/get_status_viewmodel.dart';
import '../../usecases/get_statuses_usecase_provider.dart';

final getStatusesViewModelProvider =
StateNotifierProvider<StatusListViewModel, StatusListState>((ref) {
  final currentUserId =
      ref.watch(currentUserStreamProvider).asData?.value?.uid ?? '';
  final useCase = ref.watch(getStatusesUseCaseProvider);
  return StatusListViewModel(getUseCase: useCase, currentUserId: currentUserId);
});