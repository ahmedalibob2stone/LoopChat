

import 'package:firebase_auth/firebase_auth.dart';

import '../../entities/disappearing message/disappearing_message_entity.dart';
import '../../repository/disappearing message/disappearing_message_repository.dart';

class GetDisappearingMessageUseCase {
  final DisappearingMessageRepository repository;

  GetDisappearingMessageUseCase(this.repository);

  Stream<DisappearingMessageEntity?> call({
    required String chatId,
    required String currentUserUid,

  }) {

    return repository.getDisappearingMessageSettingStream(
      currentUserUid: currentUserUid,
      chatId: chatId,
    );
  }

}
