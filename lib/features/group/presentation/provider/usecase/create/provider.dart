import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../../../user/presentation/provider/repository/repository_provider.dart';
import '../../../../domain/usecase/create/add_profile_group_usecase.dart';
import '../../../../domain/usecase/create/create_group_usecase.dart';
import '../../repository/provider.dart';

final createGroupUseCaseProvider = Provider<CreateGroupUseCase>((ref) {
  final repository = ref.read(groupRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return CreateGroupUseCase(repository,auth);
});
final AddProfileGroupUsecaseProvider = Provider<AddProfileGroupUsecase>((ref) {
  final repo = ref.watch(groupRepositoryProvider);
  return AddProfileGroupUsecase(repo);
});