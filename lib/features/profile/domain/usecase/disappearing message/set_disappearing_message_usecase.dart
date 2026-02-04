
import 'package:firebase_auth/firebase_auth.dart';

import '../../entities/disappearing message/disappearing_message_entity.dart';
import '../../repository/disappearing message/disappearing_message_repository.dart';

class SetDisappearingMessageUseCase {
  final DisappearingMessageRepository repository;

  SetDisappearingMessageUseCase(this.repository);

  Future<void> call(DisappearingMessageEntity entity, String currentUserUid,) async {

    await repository.setDisappearingMessageSetting(entity,currentUserUid);
  }
}
