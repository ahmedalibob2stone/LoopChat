import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../../common/contact/providers/shared_preference_provider.dart';
import '../../../../../data/datasource/account/security/security_local_datasorce.dart';
import '../../../../../data/repository/account/security/security_repository_impl.dart';



final securitySettingsLocalDataSourceProvider = Provider<SecuritySettingsLocalDataSource>(
      (ref) {
    final sharedPreferences = ref.watch(sharedPreferencesProvider);
    return SecuritySettingsLocalDataSourceImpl(sharedPreferences);
  },
);

final securitySettingsRepositoryProvider = Provider<SecuritySettingsRepository>(
      (ref) {
    final localDataSource = ref.watch(securitySettingsLocalDataSourceProvider);
    return SecuritySettingsRepositoryImpl(localDataSource: localDataSource);
  },
);


