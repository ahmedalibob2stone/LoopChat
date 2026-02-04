import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../contact/presentation/provider/usecases/get_app_contacts_usecases_provider.dart';
import '../../../../../../user/domain/entities/user_entity.dart';
import '../../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../viewmodel/privacy/statu/filter_statu_viewmodel.dart';
import '../../../../viewmodel/privacy/statu/status_privacy_viewmodel.dart';
import '../usecases/get_status_privacy_usecase_provider.dart';
import '../usecases/set_status_privacy_usecase_provider.dart';

final statusPrivacyProvider = StateNotifierProvider.autoDispose<StatusPrivacyViewModel, StatusPrivacyState>(
      (ref) {
    final getUseCase = ref.read(getStatusPrivacyUseCaseProvider);
    final setUseCase = ref.read(setStatusPrivacyUseCaseProvider);
    final getAppContacts = ref.watch(getAppContactsUseCaseProvider);

    return StatusPrivacyViewModel(
      getUseCase: getUseCase,
      setUseCase: setUseCase,
      getAppContactsUseCase: getAppContacts, currentUser: ref.watch(currentUserStreamProvider).asData?.value
        ,
    );
  },
);


