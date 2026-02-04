import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../domain/usecase/info/get_group_Info_usecase.dart';
import '../../state/information/group_information_state.dart';




class GetListGroupsDataViewmodel extends StateNotifier<GroupInfoState> {
  final GetGroupInfoUseCase getGroupInfoUseCase;

  GetListGroupsDataViewmodel({required this.getGroupInfoUseCase}) : super(GroupInfoState());

  Future<void> loadGroupInfo(String groupId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final group = await getGroupInfoUseCase.execute(groupId);
      state = state.copyWith(isLoading: false, groupData: group);
    } catch (e) {
      state = state.copyWith(isLoading: false,   groupData: null,
        error: 'This group no longer exists',);
    }
  }
}
