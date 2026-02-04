import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import '../../domain/repository/agora_repository.dart';
import '../datasorce/agora/agora_remote_datasorce.dart';

class AgoraRepositoryImpl implements AgoraRepository {
  final AgoraRemoteDataSource dataSource;

  AgoraRepositoryImpl({required this.dataSource});

  @override
  Future<String> getAgoraToken({required String channelId, required int uid}) {
    return dataSource.getAgoraToken(channelId: channelId, uid: uid);
  }

  @override
  Future<void> joinChannel({
    required String token,
    required String channelId,
    required int uid,
    required bool isVideo,
  }) {
    return dataSource.joinChannel(
      token: token,
      channelId: channelId,
      uid: uid,
      isVideo: isVideo,
    );
  }

  @override
  Future<void> leaveChannel() {
    return dataSource.leaveChannel();
  }

  @override
  Future<void> release() {
    return dataSource.release();
  }

  @override
  void registerEventHandlers({
    void Function(int uid)? onUserJoined,
    void Function(int uid)? onUserOffline,
    void Function(int uid)? onJoinSuccess,
    void Function(String error)? onError,
  }) {
    dataSource.registerEventHandlers(
      onUserJoined: onUserJoined,
      onUserOffline: onUserOffline,
      onJoinSuccess: onJoinSuccess,
      onError: onError,
    );
  }

  @override
  Future<RtcEngine> initialize({required String appId}) {
    return dataSource.initialize(appId: appId);
  }
}
