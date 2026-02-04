import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../user/domain/entities/user_entity.dart';
import '../../../../domain/entities/privacy/last seen and online/last_seen_and_online.dart';
import '../../../../domain/usecases/privacy/last seen and online/get_last_seen_and_online_usecase.dart';
import '../../../../domain/usecases/privacy/last seen and online/update_last_seen_and_online_usecase.dart';
class LastSeenPrivacyVisibility {
  static const everyone = 'everyone';
  static const myContacts = 'my contacts';
  static const myContactsExcept = 'my contacts except';
  static const nobody = 'nobody';

  static const labels = {
    everyone: 'Everyone',
    myContacts: 'My Contacts',
    myContactsExcept: 'My Contacts Except...',
    nobody : 'nobody',
  };
  static const sameAsLastSeen = 'same as last seen';
}
class AndOnlinePrivacyVisibility {
  static const everyone = 'everyone';
  static const myContacts = 'my contacts';
  static const myContactsExcept = 'my contacts except';
  static const nobody = 'nobody';

  static const labels = {
    everyone: 'Everyone',
    myContacts: 'My Contacts',
    myContactsExcept: 'My Contacts Except...',
    nobody : 'nobody',
  };
  static const sameAsLastSeen = 'same as last seen';
}

@immutable
class LastSeenAndOnlineState {
  final bool isLoading;
  final LastSeenAndOnlineEntity? privacySettings; // يحتوي على lastSeenVisibility, lastSeenExceptUids, onlineVisibility
  final List<UserEntity> filteredContacts;
  final List<String> excludedUids;
  final String selectedlastSeenVisibility;
  final String selectedOnlineVisibility;

  final String? error;
  final bool isSaving;
  final bool hasChanges;


  const LastSeenAndOnlineState({
    this.isLoading = false,
    this.privacySettings,
    this.filteredContacts = const [],
    this.error,
    required this.excludedUids,
    required this.selectedlastSeenVisibility,
    required this.selectedOnlineVisibility,

    this.isSaving = false,
    this.hasChanges =false
  });
  factory LastSeenAndOnlineState.initial() {
    return LastSeenAndOnlineState(
      isLoading: false,
      selectedlastSeenVisibility: 'everyone',
      selectedOnlineVisibility: 'everyone',

      excludedUids: [],
      filteredContacts: [],
      hasChanges: false,
      error: null,
    );
  }
  LastSeenAndOnlineState copyWith({
    bool? isLoading,
    LastSeenAndOnlineEntity? privacySettings,
    List<UserEntity>? filteredContacts,
    String? selectedlastSeenVisibility,
    String? selectedOnlineVisibility,

    String? error,
    bool? isSaving,
    List<String>? excludedUids,

    bool? hasChanges,
  }) {
    return LastSeenAndOnlineState(
      isLoading: isLoading ?? this.isLoading,
      privacySettings: privacySettings ?? this.privacySettings,
      filteredContacts: filteredContacts ?? this.filteredContacts,
      error: error,
      selectedlastSeenVisibility: selectedlastSeenVisibility ?? this.selectedlastSeenVisibility,
      selectedOnlineVisibility: selectedOnlineVisibility ?? this.selectedOnlineVisibility,

      isSaving: isSaving ?? this.isSaving,
      hasChanges: hasChanges ?? this.hasChanges,
      excludedUids: excludedUids ?? this.excludedUids,

    );
  }
}
class LastSeenAndOnlineViewModel extends StateNotifier<LastSeenAndOnlineState> {
  final GetLastSeenAndOnlineUseCase getUseCase;
  final UpdateLastSeenAndOnlineUseCase updateUseCase;

  LastSeenAndOnlineViewModel({
    required this.getUseCase,
    required this.updateUseCase,
  }) : super(LastSeenAndOnlineState.initial());


  Future<void> setLastSeenVisibility(String newVisibility) async {


    state = state.copyWith(
      isSaving: true,


    );

    try {
      final updatedPrivacy = LastSeenAndOnlineEntity(
        lastSeenVisibility: newVisibility,
        lastSeenExceptUids: state.privacySettings!.lastSeenExceptUids,
        onlineVisibility: state.privacySettings!.onlineVisibility,
      );
       await updateUseCase(updatedPrivacy);
      state = state.copyWith(
        privacySettings: updatedPrivacy,
        isSaving: false,
        error: null,
        excludedUids:updatedPrivacy.lastSeenExceptUids,
        selectedlastSeenVisibility: updatedPrivacy.lastSeenVisibility,
      );
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        //error: 'Failed to update privacy settings, please try again later',
        error: 'Successful update settings',

      );
    }
  }

  Future<void> setOnlineVisibility(String newVisibility) async {
    state = state.copyWith(
      isSaving: true,


    );

    try {


      final updatedPrivacy = LastSeenAndOnlineEntity(
        lastSeenVisibility: state.privacySettings!.lastSeenVisibility,
        lastSeenExceptUids: state.privacySettings!.lastSeenExceptUids,
        onlineVisibility: newVisibility,
      );
      await updateUseCase(updatedPrivacy);
      state = state.copyWith(
        privacySettings: updatedPrivacy,
        isSaving: false,
        error: null,
          selectedOnlineVisibility: updatedPrivacy.onlineVisibility

      );
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
      //  error: 'Failed to update privacy settings, please try again later',
          error: 'Successful update settings',

      );
    }
  }

  void toggleExcludedUid(String uid) {
    if (state.privacySettings == null) return;

    final currentList = List<String>.from(state.privacySettings!.lastSeenExceptUids);
    if (currentList.contains(uid)) {
      currentList.remove(uid);
    } else {
      currentList.add(uid);
    }

    final updatedPrivacy = LastSeenAndOnlineEntity(
      lastSeenVisibility: state.privacySettings!.lastSeenVisibility,
      lastSeenExceptUids: currentList,
      onlineVisibility: state.privacySettings!.onlineVisibility,
    );

    state = state.copyWith(
      privacySettings: updatedPrivacy
    );
  }
  void setExceptUids(List<String> uids) {
    state = state.copyWith(excludedUids: uids, error: null,);
  }
  Future<bool> saveExcludedUids() async {
    if (state.privacySettings == null) return false;

    state = state.copyWith(isSaving: true, error: null);

    try {
      await updateUseCase(state.privacySettings!);
      state = state.copyWith(isSaving: false, error: null);
      return true;
    } catch (_) {
      state = state.copyWith(isSaving: false, error:
      'Failed to save changes, please try again later');
      return false;
    }
  }
  void toggleSelectAll() {
    if (state.privacySettings == null) return;

    final allUids = state.filteredContacts.map((e) => e.uid).toList();
    final isAllSelected = state.privacySettings!.lastSeenExceptUids.length == allUids.length;

    final updatedPrivacy = LastSeenAndOnlineEntity(
      lastSeenVisibility: state.privacySettings!.lastSeenVisibility,
      lastSeenExceptUids: isAllSelected ? [] : allUids,
      onlineVisibility: state.privacySettings!.onlineVisibility,
    );

    state = state.copyWith(
      privacySettings: updatedPrivacy,
      hasChanges: true,
    );
  }

  List<UserEntity> get sortedContacts {
    if (state.privacySettings == null) return state.filteredContacts;

    final excluded = state.filteredContacts.where((u) => state.privacySettings!.lastSeenExceptUids.contains(u.uid));
    final included = state.filteredContacts.where((u) => !state.privacySettings!.lastSeenExceptUids.contains(u.uid));

    return [...excluded, ...included];
  }
  bool canSeeLastSeen(String viewerUid) {
    final settings = state.privacySettings;
    if (settings == null) return false;

    if (settings.lastSeenVisibility == LastSeenPrivacyVisibility.nobody) return false;

    switch (settings.lastSeenVisibility) {
      case LastSeenPrivacyVisibility.everyone:
        return !settings.lastSeenExceptUids.contains(viewerUid);
      case LastSeenPrivacyVisibility.myContacts:
        return state.filteredContacts.any((u) => u.uid == viewerUid)
            && !settings.lastSeenExceptUids.contains(viewerUid);
      case LastSeenPrivacyVisibility.myContactsExcept:
        return !settings.lastSeenExceptUids.contains(viewerUid);
      default:
        return false;
    }
  }
  bool canSeeOnlineStatus(String viewerUid) {
    final settings = state.privacySettings;
    if (settings == null) return false;

    if (settings.onlineVisibility == AndOnlinePrivacyVisibility.sameAsLastSeen) {
      return canSeeLastSeen(viewerUid);
    }

    if (settings.onlineVisibility == AndOnlinePrivacyVisibility.nobody) return false;

    switch (settings.onlineVisibility) {
      case AndOnlinePrivacyVisibility.everyone:
        return true;
      case AndOnlinePrivacyVisibility.myContacts:
        return state.filteredContacts.any((u) => u.uid == viewerUid);
      case AndOnlinePrivacyVisibility.myContactsExcept:
        return !settings.lastSeenExceptUids.contains(viewerUid); // (إن لم تنفذ onlineExceptUids بعد)
      default:
        return false;
    }
  }

  Future<void> loadDataForUser(String userId, List<UserEntity> contacts) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final privacy = await getUseCase(userId);
      state = state.copyWith(
        isLoading: false,
        privacySettings: privacy,
        filteredContacts: contacts,
        excludedUids:privacy!.lastSeenExceptUids ,
        error: null,
        selectedlastSeenVisibility:privacy.lastSeenVisibility,
          selectedOnlineVisibility:privacy.onlineVisibility,

      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Network unavailable, please try again later',
      );
    }
  }


}

