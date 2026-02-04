
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../state/ckeck/check_user_state.dart';
import '../../../viewmodel/ckeck/ckeck_user_viewmodel.dart';
import '../../usecases/user_usecase_provider.dart';


final checkUserViewModelProvider =
StateNotifierProvider<CheckUserViewModel, CheckUserState>((ref) {
  final useCase = ref.read(getMyDataStreamUseCaseProvider);
  return CheckUserViewModel(useCase);
});
