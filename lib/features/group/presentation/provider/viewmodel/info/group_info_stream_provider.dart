
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../state/information/group_information_state.dart';
import '../../../viewmodel/info/get_list_groups_data_viewmodel.dart';
import '../../usecase/info/provider.dart';

final groupInformationViewModelProvider = StateNotifierProvider.family<GetListGroupsDataViewmodel,
    GroupInfoState, String>(
      (ref, groupId) {
    final useCase = ref.watch(getGroupInfoUseCaseProvider);
    final viewModel = GetListGroupsDataViewmodel(getGroupInfoUseCase: useCase);
    viewModel.loadGroupInfo(groupId);
    return viewModel;
  },
);
