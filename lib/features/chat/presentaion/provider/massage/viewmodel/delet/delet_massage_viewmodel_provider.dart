import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/chat/presentaion/provider/massage/usecase/provider.dart';

import '../../../../state/massage/dalet_massages_state.dart';
import '../../../../viewmodel/massage/deleting/delet_massage_viewmodel.dart';




final deleteMassagesViewModelProvider =
StateNotifierProvider.autoDispose<DeleteMassagesViewModel, DaletMassagesState>((ref) {

  final deleteMessageUseCase = ref.read(deleteMessageUseCaseProvider);
  return DeleteMassagesViewModel(

    deleteMessageUseCase: deleteMessageUseCase,

  );
});
