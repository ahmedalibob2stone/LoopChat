
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/add/user_info_state.dart';
import '../../viewmodel/update/updateing_profile_viewmodel.dart';
import '../usecases/user_usecase_provider.dart';


final UpdateProfileViewModelProvider =
StateNotifierProvider<UpdateProfileViewModel,UserInfoState>((ref) {
  final updateUserName = ref.read(updateUserNameUseCaseProvider);
  final updateUserStatu = ref.read(updateUserStatusUseCaseProvider);
  final updateProfileImage = ref.read(updateProfileImageUseCaseProvider);
  final getUserDataStream = ref.read(getMyDataStreamUseCaseProvider);


  return UpdateProfileViewModel(
    getMyDataStreamUseCase:getUserDataStream,
    updateProfileImageUseCase: updateProfileImage,
    updateUserStatusUseCase: updateUserStatu,
    updateUserNameUseCase: updateUserName,
  );
});