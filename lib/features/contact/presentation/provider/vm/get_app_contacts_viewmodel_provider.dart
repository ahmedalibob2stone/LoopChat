import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../state/get_app_contacts_state.dart';
import '../../viewmodel/get_app_contacts_viewmodel.dart';
import '../usecases/get_app_contacts_usecases_provider.dart';

final getAppContactsViewModelProvider = StateNotifierProvider<GetAppContactsViewModel,
    GetAppContactsState>((ref) {
  final getAppContacts = ref.watch(getAppContactsUseCaseProvider);
  final currentUser = ref.watch(currentUserStreamProvider).value;
  final currentPhoneNumber = currentUser?.phoneNumber ?? '';
  final isBlockedUsers=ref.read(isBlockedUsersUseCaseProvider);

  return GetAppContactsViewModel(getAppContactsUseCase: getAppContacts,
    currentUserPhone: currentPhoneNumber, isBlockedUsersUseCase: isBlockedUsers,
    currentUserUid: currentUser!.uid,


  );
});
