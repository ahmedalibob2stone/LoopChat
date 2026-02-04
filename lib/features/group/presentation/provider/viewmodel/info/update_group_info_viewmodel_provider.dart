
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../state/update/update_group_info_state.dart';
import '../../../viewmodel/info/update_group_info_viewmodel.dart';
import '../../usecase/info/provider.dart';

final updateGroupInfoViewModelProvider = StateNotifierProvider<UpdateGroupInfoViewModel, UpdateGroupInfoState>((ref) {
  final useCase = ref.watch(updateGroupInfoUseCaseProvider);
  return UpdateGroupInfoViewModel(updateGroupInfoUseCase: useCase);
});