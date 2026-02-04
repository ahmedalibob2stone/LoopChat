
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/usecases/privacy/calls/get_privacy_calls_usecase.dart';
import '../../../../domain/usecases/privacy/calls/update_privacy_calls_usecase.dart';

class PrivacyCallsState {
  final bool silenceUnknownCallers;
  final String? errorMessage;
  final String? successMessage;

  const PrivacyCallsState({
    required this.silenceUnknownCallers,
    this.errorMessage,
    this.successMessage,
  });
  PrivacyCallsState copyWith({
    bool? silenceUnknownCallers,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
  }) {
    return PrivacyCallsState(
      silenceUnknownCallers: silenceUnknownCallers ?? this.silenceUnknownCallers,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
    );
  }


  factory PrivacyCallsState.initial() {
    return const PrivacyCallsState(
      silenceUnknownCallers: false,
      errorMessage: null,
      successMessage: null,
    );
  }
}

class PrivacyCallsViewModel extends StateNotifier<PrivacyCallsState> {
  final GetPrivacyCallsUseCase getUseCase;
  final UpdatePrivacyCallsUseCase updateUseCase;

  PrivacyCallsViewModel({
    required this.getUseCase,
    required this.updateUseCase,
  }) : super(PrivacyCallsState.initial()) {
    _load();
  }

  Future<void> _load() async {

    try {
      final result = await getUseCase();
      state = state.copyWith(
        silenceUnknownCallers: result.silenceUnknownCallers,
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: "Failed to update settings. Please try again later.",
      );
    }
  }


  Future<void> toggleSilenceSetting(bool newValue) async {
    // أولًا حدث الـ state محليًا
    state = state.copyWith(silenceUnknownCallers: newValue);

    try {
      await updateUseCase(newValue);
      state = state.copyWith(successMessage: "Settings updated successfully.");
    } catch (e) {
      // إذا فشل، عدّل القيمة للوراء
      state = state.copyWith(
        silenceUnknownCallers: !newValue,
        errorMessage: "Failed to update settings. Please try again later.",
      );
    }
  }


  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }
}
