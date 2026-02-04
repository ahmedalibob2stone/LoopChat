import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../state/get_all_contacts_state.dart';
import '../../viewmodel/get_all_contacts_viewmodel.dart';
import '../repository/get_all_contacts_repository_provider.dart';

final contactsControllerProvider =
StateNotifierProvider<GetAllContactsViewModel, GetAllContactsState>(
      (ref) {
    final useCase = ref.watch(getAllContactsUseCaseProvider);
    const currentUserPhone = '+967xxxxxxxx';
    const currentUserCountry = 'YE';
   final isBlockedUsers=ref.read(isBlockedUsersUseCaseProvider);
    final currentUser = ref.watch(currentUserStreamProvider).value;
    return GetAllContactsViewModel(
      getAllContactsUseCase: useCase,
      currentUserPhone: currentUserPhone,
      currentUserCountry: currentUserCountry,
       isBlockedUsersUseCase: isBlockedUsers, currentUerUid: currentUser!.uid,
    );
  },
);
