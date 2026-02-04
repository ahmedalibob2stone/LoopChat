

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/user_provider.dart';
import '../../../state/manage/manage_members_state.dart';
import '../../../viewmodel/mange/mange_members_viewmodel.dart';
import '../../usecase/info/provider.dart';
import '../../usecase/mange/provider.dart';

final MangeMembersViewModelProvider =
StateNotifierProvider<MangeMembersViewmodel, MangeMembersState>((ref) {
  final addUseCase = ref.read(addUsersUseCaseProvider);
  final deleteUseCase = ref.read(deleteMemberUseCaseProvider);
  final addAdminUseCase = ref.read(addAdminUseCaseProvider);
  final removeAdminUseCase = ref.watch(removeAdminUseCaseProvider);
  final getGroupDataUseCase = ref.watch(getGroupDataUseCaseProvider);
  final currentUserUid = ref.read(cachedCurrentUserProvider)!.uid;
  final deleteGroupUseCase=ref.read(deleteGroupUseCaseProvider);
  final useCase = ref.watch(leaveGroupUseCaseProvider);

  return MangeMembersViewmodel(
    addMembersUseCase: addUseCase,
    removeMemberUseCase: deleteUseCase,
    addAdminUseCase: addAdminUseCase,
    removeAdminUseCase: removeAdminUseCase,
    getGroupDataUseCase: getGroupDataUseCase, currentUserId:currentUserUid,
    deleteGroupUseCase: deleteGroupUseCase, leaveGroupUseCase: useCase,
    //deleteGroupUseCaseProvider
  );
});

