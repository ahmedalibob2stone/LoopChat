import '../../repository/agora_repository.dart';

class JoinChannelUseCase {

  final AgoraRepository repository;

  JoinChannelUseCase(this.repository);

  Future<void> execute({
    required String token,
    required String channelId,
    required int uid,
    required bool isVideo,
  }) async{

    return repository.joinChannel(
      token: token,
      channelId: channelId,
      uid: uid,
      isVideo: isVideo,
    );
  }

}
