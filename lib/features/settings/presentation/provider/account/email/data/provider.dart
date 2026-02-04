import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../../../../../../common/contact/providers/shared_preference_provider.dart';
import '../../../../../data/datasource/account/email/email_local_datasorce.dart';
import '../../../../../data/repository/account/email/email_repository_impl.dart';
import '../../../../../domain/repository/account/email/email_repository.dart';

final emailLocalDataSourceProvider = Provider<EmailLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return EmailLocalDataSourceImpl(prefs);
});

final emailRepositoryProvider = Provider<EmailRepository>((ref) {
  final local = ref.watch(emailLocalDataSourceProvider);
  return EmailRepositoryImpl(localDataSource: local);
});
