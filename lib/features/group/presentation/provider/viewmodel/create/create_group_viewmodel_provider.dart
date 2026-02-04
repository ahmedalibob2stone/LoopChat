
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/create/create_group_state.dart';
import '../../../viewmodel/create/create_group_viewmodel.dart';
import '../../usecase/create/provider.dart';

final CreateGroupViewModelProvider =
StateNotifierProvider<CreateGroupController, GroupState>((ref) {
  final useCase = ref.read(createGroupUseCaseProvider);
  final profilegroup= ref.read(AddProfileGroupUsecaseProvider);

  return CreateGroupController(createGroupUseCase: useCase,
      addProfileGroupUsecase: profilegroup,
      );
});

