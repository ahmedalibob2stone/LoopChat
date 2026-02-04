import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../../domain/usecase/info/get_admin_uid_usecase.dart';
import '../../../../domain/usecase/manage/add_admin_usecase.dart';
import '../../../../domain/usecase/manage/add_users_usecase.dart';
import '../../../../domain/usecase/manage/delete_group_usecase.dart';
import '../../../../domain/usecase/manage/delete_member_usecase.dart';
import '../../../../domain/usecase/manage/leave_group_usecase.dart';
import '../../../../domain/usecase/manage/remove_admin_usecase.dart';
import '../../repository/provider.dart';




final deleteGroupUseCaseProvider = Provider<DeleteGroupUseCase>((ref) {
  final repo = ref.watch(groupRepositoryProvider);
  return DeleteGroupUseCase(repo);
});





// Get Admin UID UseCase
final getAdminUidUseCaseProvider = Provider<GetAdminUidUseCase>((ref) {
  final repo = ref.watch(groupRepositoryProvider);
  return GetAdminUidUseCase(repo);
});
final groupAdminUidProvider = FutureProvider.family<String, String>((ref, groupId) {
  final getAdminUidUseCase = ref.watch(getAdminUidUseCaseProvider);
  return getAdminUidUseCase.execute(groupId);
});

final addUsersUseCaseProvider = Provider<AddUsersToGroupUseCase>((ref) {
  final repository = ref.read(groupRepositoryProvider);
  return AddUsersToGroupUseCase(repository);
});

final deleteMemberUseCaseProvider = Provider<DeleteMemberFromGroupUseCase>((ref) {
  final repository = ref.read(groupRepositoryProvider);
  return DeleteMemberFromGroupUseCase(repository);
});



final addAdminUseCaseProvider = Provider<AddAdminUseCase>((ref) {
  final repository = ref.watch(groupRepositoryProvider);
  return AddAdminUseCase(repository);
});

final removeAdminUseCaseProvider = Provider<RemoveAdminUseCase>((ref) {
  final repository = ref.watch(groupRepositoryProvider);
  return RemoveAdminUseCase(repository);
});


final leaveGroupUseCaseProvider = Provider<LeaveGroupUseCase>((ref) {
  final repo = ref.watch(groupRepositoryProvider);
  return LeaveGroupUseCase(repo);
});

