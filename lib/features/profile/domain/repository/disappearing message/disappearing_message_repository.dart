

import '../../entities/disappearing message/disappearing_message_entity.dart';

abstract class DisappearingMessageRepository {
  Future<void> setDisappearingMessageSetting(DisappearingMessageEntity entity,String currentUserUid
      );
  Stream<DisappearingMessageEntity?> getDisappearingMessageSettingStream({
    required String currentUserUid,
    required String chatId,
  });
}
