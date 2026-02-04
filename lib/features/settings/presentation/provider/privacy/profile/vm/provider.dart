

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../viewmodel/privacy/profile/privacy_profile_viewmodel.dart';
import '../usecases/get_profile_privacy_usecase_provider.dart';
import '../usecases/update_profile_privacy_usecase_provider.dart';

final profilePrivacyProvider = StateNotifierProvider<ProfilePhotoPrivacyViewModel, ProfilePhotoPrivacyState>(
      (ref) {
    final getUseCase = ref.watch(getProfilePrivacyUseCaseProvider);
    final updateUseCase = ref.watch(updateProfilePrivacyUseCaseProvider);
    return ProfilePhotoPrivacyViewModel(getUseCase: getUseCase, updateUseCase:
    updateUseCase,);
  },
);

final profilePrivacyForUserProvider = StateNotifierProvider.family<
    ProfilePhotoPrivacyViewModel, ProfilePhotoPrivacyState, String>(
      (ref, userId) {
    final getUseCase = ref.watch(getProfilePrivacyUseCaseProvider);
    final updateUseCase = ref.watch(updateProfilePrivacyUseCaseProvider);
    final vm = ProfilePhotoPrivacyViewModel(
      getUseCase: getUseCase,
      updateUseCase: updateUseCase,
    );

    return vm;
  },
);

