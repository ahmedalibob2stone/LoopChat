import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/utilities/network/check_internet.dart';
import '../../../../../user/domain/entities/user_entity.dart';
import '../../../../domain/entities/privacy/privacy_profile/privacy_profile_entity.dart';
import '../../../../domain/usecases/privacy/profile/get_privacy_profile_settings_usecase.dart';
import '../../../../domain/usecases/privacy/profile/update_privacy_profile_settings_usecase.dart';
class ProfilePrivacyVisibility {
  static const everyone = 'everyone';
  static const myContacts = 'my contacts';
  static const myContactsExcept = 'my contacts except';
  static const Nobody = 'Nobody';

  static const labels = {
    everyone: 'Everyone',
    myContacts: 'My Contacts',
    myContactsExcept: 'My Contacts Except...',
    Nobody : 'Nobody',
  };
}


@immutable
class ProfilePhotoPrivacyState {
  final bool isLoading;
  final ProfileEntity? profilePrivacy;
  final List<UserEntity> filteredContacts;
  final String selectedVisibility;
  final List<String> excludedUids;
  final String? error;
  final bool isSaving;
  final bool hasChanges;

  const ProfilePhotoPrivacyState({
    this.isLoading = false,
    this.profilePrivacy,
    this.filteredContacts = const [],
    this.error,
    required this.selectedVisibility,
    required this.excludedUids,
    this.isSaving = false,
    this.hasChanges = false,
  });
  factory ProfilePhotoPrivacyState.initial() {
    return ProfilePhotoPrivacyState(
      isLoading: false,
      selectedVisibility: 'everyone',
      excludedUids: [],
      filteredContacts: [],
      hasChanges: false,
      error: null,
    );
  }
  ProfilePhotoPrivacyState copyWith({
    bool? isLoading,
    ProfileEntity? profilePrivacy,
    List<UserEntity>? filteredContacts,
    String? error,
    String? selectedVisibility,
    List<String>? excludedUids,
    bool? isSaving,
    bool? hasChanges,
  }) {
    return ProfilePhotoPrivacyState(
      isLoading: isLoading ?? this.isLoading,
      profilePrivacy: profilePrivacy ?? this.profilePrivacy,
      filteredContacts: filteredContacts ?? this.filteredContacts,
      error: error,
      selectedVisibility: selectedVisibility ?? this.selectedVisibility,
      excludedUids: excludedUids ?? this.excludedUids,
      isSaving: isSaving ?? this.isSaving,
      hasChanges: hasChanges ?? this.hasChanges,
    );
  }
}

class ProfilePhotoPrivacyViewModel extends StateNotifier<ProfilePhotoPrivacyState> {
  final GetProfilePrivacyUseCase getUseCase;
  final UpdateProfilePrivacyUseCase updateUseCase;

  ProfilePhotoPrivacyViewModel({
    required this.getUseCase,
    required this.updateUseCase,
  }) : super(ProfilePhotoPrivacyState.initial());
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();
  Future<void> loadData(List<UserEntity> contacts) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final entity = await await getUseCase();
      state = state.copyWith(
        isLoading: false,
        selectedVisibility: entity.visibility,
        excludedUids: entity.exceptUids,
        filteredContacts: contacts,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
          error: 'Failed to load settings.'      );
    }
  }

  Future<void> setProfilePhotoVisibility(String visibility) async {


    try {

    final entity = ProfileEntity(
    visibility: visibility,
    exceptUids: state.excludedUids,
    );
      await updateUseCase(entity);

      state = state.copyWith(
        selectedVisibility: visibility,
        hasChanges: false,
      );
    } catch (_) {
      state = state.copyWith(error: 'Something went wrong.');

    }
  }

  void toggleExcludedUid(String uid) {
    final currentList = List<String>.from(state.excludedUids);
    if (currentList.contains(uid)) {
      currentList.remove(uid);
    } else {
      currentList.add(uid);
    }
    state = state.copyWith(excludedUids: currentList, hasChanges: true);
  }

  void toggleSelectAll() {
    final allUids = state.filteredContacts.map((c) => c.uid).toList();
    final isAllSelected = allUids.every((uid) => state.excludedUids.contains(uid));

    state = state.copyWith(
      excludedUids: isAllSelected ? [] : allUids,
      hasChanges: true,
    );
  }

  Future<bool> saveChanges() async {
  if (!await checkInternetConnection.checkInternet()) {
  state = state.copyWith(error: 'Network unavailable. Please try again later.');
  return false;
  }

  state = state.copyWith(isLoading: true, error: null);

  try {
  final entity =ProfileEntity (
  visibility: state.selectedVisibility,
  exceptUids: state.excludedUids,
  );

  await updateUseCase(entity);

  state = state.copyWith(isLoading: false, hasChanges: false);
  return true;
  } catch (e) {
  state = state.copyWith(isLoading: false, error: 'Failed to save exclusions.');
  return false;
  }
  }

  List<UserEntity> get sortedContacts {
    if (state.profilePrivacy == null) return state.filteredContacts;

    final excluded = state.filteredContacts.where(
          (u) => state.profilePrivacy!.exceptUids.contains(u.uid),
    );

    final included = state.filteredContacts.where(
          (u) => !state.profilePrivacy!.exceptUids.contains(u.uid),
    );

    return [...excluded, ...included];
  }
  ProfileEntity ? get currentUserProfilePrivacy => state.profilePrivacy;
  void setExceptUids(List<String> uids) {
    state = state.copyWith(excludedUids: uids, error: null,);
  }
  bool checkIfViewerInContacts(String profileOwnerUid, String viewerUid) {
    final contacts = state.filteredContacts; // يجب تحميل جهات اتصال المستخدم صاحب الملف
    return contacts.any((contact) => contact.uid == viewerUid);
  }
  bool canSeeProfilePhoto({required String profileOwnerUid, required String viewerUid,
    required List<String> ownerContactUids,}) {
    if (profileOwnerUid == viewerUid) return true;

    final settings = state.profilePrivacy;
    if (settings == null) return false;

    switch (settings.visibility) {
      case ProfilePrivacyVisibility.everyone:
        return !settings.exceptUids.contains(viewerUid);

      case ProfilePrivacyVisibility.myContacts:
        final isContact = ownerContactUids.contains(viewerUid);
        return isContact && !settings.exceptUids.contains(viewerUid);

      case ProfilePrivacyVisibility.myContactsExcept:
        final isContact = ownerContactUids.contains(viewerUid);
        return isContact && !settings.exceptUids.contains(viewerUid);

      case ProfilePrivacyVisibility.Nobody:
        return false;

      default:
        return false;
    }
  }

}
