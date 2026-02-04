
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/contacts_service.dart';



final getContactsProvider = FutureProvider((ref) {
  final selectContactRepository = ref.watch(selectContactsRepositoryProvider);
  return selectContactRepository.getContacts();
});