import '../../entities/message/message_entity.dart';
import '../../repository/massage/chat_message_repository.dart';

class GetGroupChatStreamUseCase {
  final IChatMessageRepository repository;

  GetGroupChatStreamUseCase(this.repository);

  Stream<List<MessageEntity>> execute(String groupId) {
    return repository.getGroupChatStream(groupId);
  }
}