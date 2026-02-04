

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/user_provider.dart';
import '../../../state/information/group_information_state.dart';
import '../../../viewmodel/info/group_information_viewmodel.dart';
import '../../usecase/info/provider.dart';

final groupInfoViewModelProvider =
StateNotifierProvider<GroupInfoViewModel, GroupInfoState>((ref) {
  final getGroupDataUseCase = ref.watch(getGroupDataUseCaseProvider);
  final currentUserUid = ref.read(cachedCurrentUserProvider)!.uid;

  return GroupInfoViewModel(getGroupDataUseCase: getGroupDataUseCase,
      currentUserId: currentUserUid);

});
