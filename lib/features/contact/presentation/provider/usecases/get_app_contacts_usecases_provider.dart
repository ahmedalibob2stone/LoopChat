import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/usecase/get_app_contacts.dart';
import '../datasorce/get_all_contacts_datasorce_provider.dart';

final getAppContactsUseCaseProvider = Provider<GetAppContactsUseCase>((ref) {
  final repository = ref.read(contactRepositoryProvider);

  // ضع القيم الصحيحة هنا حسب التطبيق
  const currentUserPhone = '+967xxxxxxxx';
  const currentUserCountry = 'YE';

  return GetAppContactsUseCase(
    repository: repository,
    currentUserCountry: currentUserCountry,
    currentUserPhone: currentUserPhone,
  );
});