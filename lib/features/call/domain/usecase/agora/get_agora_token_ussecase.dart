import '../../repository/agora_repository.dart';

class GetAgoraTokenUseCase {
  final AgoraRepository repository;

  GetAgoraTokenUseCase(this.repository);

  Future<String> execute({required String channelId, required int uid}) {
    return repository.getAgoraToken(channelId: channelId, uid: uid);
  }
}
