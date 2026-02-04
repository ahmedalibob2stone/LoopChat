import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../contact/presentation/provider/vm/get_app_contacts_viewmodel_provider.dart';
import '../../../../../../contact/presentation/state/get_app_contacts_state.dart';
import '../../../../../../profile/presentation/provider/block/vm/viewmodel_provider.dart';
import '../vm/provider.dart';

final profilePhotoVisibilityProvider =
FutureProvider.family<bool, Map<String, String>>((ref, params) async {
  final currentUserId = params['currentUserId'] ?? '';
  final otherUserId = params['otherUserId'] ?? '';

  if (currentUserId.isEmpty || otherUserId.isEmpty || currentUserId == otherUserId) {
    return true; // يمكن عرض الصورة لنفسه
  }

  // تحقق من الحظر أولاً
  final blockVm = ref.read(blockUserViewModelProvider.notifier);
  final isBlocked = await blockVm.isblockUserUseCase.isBlocked(
    otherUserId: otherUserId,
  );

  final iBlocked = isBlocked['iBlocked'] ?? false;
  final heBlocked = isBlocked['heBlocked'] ?? false;
  if (iBlocked||heBlocked) return false;

  // جهات الاتصال
  final contactsState = ref.watch(getAppContactsViewModelProvider);
  final ownerContactUids = contactsState.contacts.map((e) => e.uid).toList();

  // إذا لم تُحمّل جهات الاتصال بعد، أرجع false مباشرة لتجنب الانتظار
  if (contactsState.status != GetAppContactsState.initial()) {
    return false;
  }
  final privacyVm = ref.read(profilePrivacyForUserProvider(otherUserId).notifier);

  final settings = privacyVm.currentUserProfilePrivacy;
  if (settings == null) return false;

  final isPrivacyAllowed = privacyVm.canSeeProfilePhoto(
    profileOwnerUid: otherUserId,
    viewerUid: currentUserId,
    ownerContactUids: ownerContactUids,
  );

  return isPrivacyAllowed;
});
