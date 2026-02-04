import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/profile/domain/entities/disappearing%20message/disappearing_message_entity.dart';
import 'package:async/async.dart';

import '../../../../../core/utilities/network/check_internet.dart';
import '../../../../chat/domain/entities/message/message_entity.dart';
import '../../../domain/usecase/disappearing message/get_disappearing_message_usecase.dart';
import '../../../domain/usecase/disappearing message/set_disappearing_message_usecase.dart';

class DisappearingMessageState {
  final bool isLoading;
  final String? errorMessage;
  final DisappearingMessageEntity? currentSetting;
  final bool lastOperationSuccess;

  // القيم المؤقتة لاختيار المستخدم
  final int? tempSelectedHours;
  final bool? tempIsEnabled;

  const DisappearingMessageState({
    required this.isLoading,
    this.errorMessage,
    this.currentSetting,
    required this.lastOperationSuccess,
    this.tempSelectedHours,
    this.tempIsEnabled,
  });

  factory DisappearingMessageState.initial() => const DisappearingMessageState(
    isLoading: false,
    errorMessage: null,
    currentSetting: null,
    lastOperationSuccess: false,
    tempSelectedHours: null,
    tempIsEnabled: null,
  );

  DisappearingMessageState copyWith({
    bool? isLoading,
    String? errorMessage,
    DisappearingMessageEntity? currentSetting,
    bool? lastOperationSuccess,
    int? tempSelectedHours,
    bool? tempIsEnabled,
  }) {
    return DisappearingMessageState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      currentSetting: currentSetting ?? this.currentSetting,
      lastOperationSuccess: lastOperationSuccess ?? this.lastOperationSuccess,
      tempSelectedHours: tempSelectedHours ?? this.tempSelectedHours,
      tempIsEnabled: tempIsEnabled ?? this.tempIsEnabled,
    );
  }
}

class DisappearingMessageController extends StateNotifier<DisappearingMessageState> {
  final AutoDisposeRef ref;
  final GetDisappearingMessageUseCase _getUseCase;
  final SetDisappearingMessageUseCase _setUseCase;
  final String currentUserUid;
  StreamSubscription? _settingSub;
  StreamSubscription? _messagesCombinedSub;
  bool _isDisposed = false;

  final StreamController<List<MessageEntity>> _filteredMessagesController =
  StreamController<List<MessageEntity>>.broadcast();

  Stream<List<MessageEntity>> get filteredMessagesStream =>
      _filteredMessagesController.stream;

  DisappearingMessageController(
      this.ref,
      this._getUseCase,
      this._setUseCase,
      this.currentUserUid
      ) : super(DisappearingMessageState.initial());

  CheckInternetConnection checkInternetConnection=CheckInternetConnection();



  void startListeningSetting({required String chatId}) {
    _settingSub?.cancel();
    state = state.copyWith(isLoading: true);

    if (_isDisposed) return;

    _settingSub = _getUseCase
        .call(chatId: chatId, currentUserUid: currentUserUid)
        .listen((entity) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        currentSetting: entity,
        errorMessage: null,
        tempSelectedHours: null,
        tempIsEnabled: null,
      );
    }, onError: (err) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: err.toString(),
      );
    });
  }

  void clearTransientFlags() {
    state = state.copyWith(errorMessage: null, lastOperationSuccess: false);
  }
  Future<void> setSetting({
    required String chatId,
    required int durationInHours,
    required bool isEnabled,
  }) async {
    state = state.copyWith(isLoading: true);

     if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: "No internet connection ",
        tempSelectedHours: durationInHours,
        tempIsEnabled: null,
      );
      return ;
    }


    try {
      final entity = DisappearingMessageEntity(
        chatId: chatId,
        userId: currentUserUid,
        durationInHours: durationInHours,
        isEnabled: isEnabled,
      );

      await _setUseCase.call(entity, currentUserUid);

      state = state.copyWith(
        isLoading: false,
        lastOperationSuccess: true,
        currentSetting: entity,
        tempSelectedHours: durationInHours,
        tempIsEnabled: isEnabled,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        tempSelectedHours: null,
        tempIsEnabled: null,
      );
    }
  }


  Stream<List<MessageEntity>> getFilteredMessagesStream({
    required Stream<List<MessageEntity>> messagesStream,
    required String chatId,
  }) {
    final settingsStream = _getUseCase.call(chatId: chatId, currentUserUid: currentUserUid);

    final combined = StreamZip([messagesStream, settingsStream]).asyncMap<List<MessageEntity>>(
          (values) async {
        final List<MessageEntity> messages = values[0] as List<MessageEntity>;
        final DisappearingMessageEntity? setting = values[1] as DisappearingMessageEntity?;

        if (setting == null || !setting.isEnabled || setting.durationInHours == 0) {
          return messages;
        }

        final expiry = Duration(hours: setting.durationInHours);
        final now = DateTime.now();

        return messages.where((m) {
          try {
            return now.difference(m.time) < expiry;
          } catch (_) {
            return true;
          }
        }).toList();
      },
    );

    return combined;
  }

  void bindAndFilterMessagesStream({
    required Stream<List<MessageEntity>> messagesStream,
    required String chatId,
  }) {
    _messagesCombinedSub?.cancel();

    final combinedStream = getFilteredMessagesStream(
      messagesStream: messagesStream,
      chatId: chatId,
    );

    _messagesCombinedSub = combinedStream.listen(
          (filtered) {
        if (!_filteredMessagesController.isClosed) _filteredMessagesController.add(filtered);
      },
      onError: (err) {
        if (!_filteredMessagesController.isClosed) _filteredMessagesController.addError(err);
      },
    );
  }

  @override
  void stopListening() {
    _isDisposed = true;
    _settingSub?.cancel();
    _messagesCombinedSub?.cancel();
    if (!_filteredMessagesController.isClosed) _filteredMessagesController.close();
  }
}
