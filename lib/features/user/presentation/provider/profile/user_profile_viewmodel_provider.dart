import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../viewmodel/profile/user_profile_viewmodel.dart';
import '../stream_provider/stream_providers.dart';
import '../usecases/user_usecase_provider.dart';



final userProfileViewModelProvider =
StateNotifierProvider<UserProfileViewModel, UserProfileState>((ref) {
  final isBlockedUsersUseCase = ref.watch(isBlockedUsersUseCaseProvider);
  final getUserByIdUseCase = ref.watch(getUserByIdUseCaseProvider);
  final currentUser = ref.watch(currentUserStreamProvider).value;
  return UserProfileViewModel(isBlockedUsersUseCase, getUserByIdUseCase,currentUser!.uid);
});
