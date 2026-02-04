

import '../../../domain/entities/disappearing message/disappearing_message_entity.dart';
import '../../../domain/repository/disappearing message/disappearing_message_repository.dart';
import '../../datasource/disappearing message/disappearing_message_remote_datasource.dart';
import '../../model/disappearing message/disappearing_message_model.dart';

class DisappearingMessageRepositoryImpl
    implements DisappearingMessageRepository {
  final DisappearingMessageRemoteDataSource remoteDataSource;

  DisappearingMessageRepositoryImpl(this.remoteDataSource);

  @override
  Future<void> setDisappearingMessageSetting(
      DisappearingMessageEntity entity,
   String currentUserUid

  ) async {
    final model = DisappearingMessageModel(
      chatId: entity.chatId,
      userId: entity.userId,
      durationInHours: entity.durationInHours,
      isEnabled: entity.isEnabled,
    );
    await remoteDataSource.setDisappearingMessageSetting(model: model, currentUserUid:currentUserUid
    );
  }
  @override
  Stream<DisappearingMessageEntity?> getDisappearingMessageSettingStream({
    required String currentUserUid,
    required String chatId,
  }) {
    return remoteDataSource.getDisappearingMessageSettingStream(
      currentUserUid: currentUserUid,
      chatId: chatId,
    );
  }

}
