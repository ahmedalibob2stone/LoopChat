import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../../../user/presentation/provider/repository/repository_provider.dart';
import '../../../../domain/usecase/info/get_group_Info_usecase.dart';
import '../../../../domain/usecase/info/get_group_data_usecase.dart';
import '../../../../domain/usecase/info/get_user_by_phyone.dart';
import '../../../../domain/usecase/info/update_group_info_usecase.dart';
import '../../repository/provider.dart';

final updateGroupInfoUseCaseProvider = Provider<UpdateGroupInfoUseCase>((ref) {
  final repository = ref.watch(groupRepositoryProvider);
  final authRepository = ref.read(userRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return UpdateGroupInfoUseCase(repository,auth);
});

final getGroupDataUseCaseProvider = Provider<GetGroupDataUseCase>((ref) {
  final repository = ref.watch(groupRepositoryProvider);
  return GetGroupDataUseCase(repository);
});


final getGroupInfoUseCaseProvider = Provider<GetGroupInfoUseCase>((ref) {
  final repository = ref.watch(groupRepositoryProvider);
  return GetGroupInfoUseCase(repository);
});
final findUserIdByPhoneUseCaseProvider = Provider<FindUserIdByPhoneUseCase>((ref) {
  final repository = ref.watch(groupRepositoryProvider);
  return FindUserIdByPhoneUseCase(repository);
});


final findUserIdByPhoneProvider = FutureProvider.family<String?, String>((ref, phoneNumber) {
  final useCase = ref.watch(findUserIdByPhoneUseCaseProvider);
  return useCase.execute(phoneNumber: phoneNumber);
});