import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/usecases/privacy/auto disappear message/get_default_disappear_timer_usecase.dart';
import '../../../../domain/usecases/privacy/auto disappear message/set_default_disappear_timer_usecase.dart';

// الحالة
class AutoDisappearState {
  final int? selectedIndex; // رقم الخيار المحدد
  final String? errorMessage;

  AutoDisappearState({
    this.selectedIndex,
    this.errorMessage,
  });

  // copyWith بسيط وواضح
  AutoDisappearState copyWith({
    int? selectedIndex,
    String? errorMessage,
  }) {
    return AutoDisappearState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// ViewModel
class AutoDisappearViewModel extends StateNotifier<AutoDisappearState> {
  final GetDefaultDisappearTimerUseCase getUseCase;
  final SetDefaultDisappearTimerUseCase setUseCase;

  static const List<String> options = [
    '24 hours',
    '7 days',
    '90 days',
    'disable',
  ];

  AutoDisappearViewModel({
    required this.getUseCase,
    required this.setUseCase,
  }) : super(AutoDisappearState()) {
    _loadInitialState();
  }

  // تحميل القيمة المحفوظة عند البداية
  Future<void> _loadInitialState() async {
    try {
      final timer = await getUseCase.call();

      if (timer == null) {
        state = state.copyWith(selectedIndex: null);
        return;
      }

      // تحويل النص إلى index
      final index = options.indexWhere((element) => element == timer);
      state = state.copyWith(selectedIndex: index >= 0 ? index : null);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> selectOption(int index) async {
    try {
      final selectedTimer = options[index];
      await setUseCase.call(selectedTimer);
      state = state.copyWith(selectedIndex: index, errorMessage: null); // تحديث state
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

}
