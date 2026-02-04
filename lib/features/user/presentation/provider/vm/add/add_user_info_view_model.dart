import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../state/add/user_info_state.dart';
import '../../../viewmodel/add/add_user_info_viewmodel.dart';

import '../../usecases/user_usecase_provider.dart';


final UserInfoViewModelProvider =
StateNotifierProvider<AddUserInfoViewModel, UserInfoState>((ref) {
  final getMyDataStreamUseCase = ref.read(getMyDataStreamUseCaseProvider);
  final addUserNameUseCase = ref.read(addUserNameUseCaseProvider);
  final addUserStatusUseCase = ref.read(addUserStatusUseCaseProvider);
  final addProfileImageUseCase = ref.read(addProfileImageUseCaseProvider);
  final SaveUserDataToFirebaseUseCase=ref.read(saveUserDataToFirebaseUseCaseProvider);

  return AddUserInfoViewModel(
    getMyDataStreamUseCase,
      addUserNameUseCase,
      addUserStatusUseCase,
      addProfileImageUseCase,
  SaveUserDataToFirebaseUseCase
  );
});


