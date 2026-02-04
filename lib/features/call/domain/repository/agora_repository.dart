import 'package:agora_rtc_engine/agora_rtc_engine.dart';


abstract class AgoraRepository {
  Future<String> getAgoraToken({required String channelId, required int uid});
  Future<void> joinChannel({
    required String token,
    required String channelId,
    required int uid,
    required bool isVideo,
  });
  Future<void> leaveChannel();
  Future<void> release();
  void registerEventHandlers({
    void Function(int uid)? onUserJoined,
    void Function(int uid)? onUserOffline,
    void Function(int uid)? onJoinSuccess,
    void Function(String error)? onError,
  });
  Future<RtcEngine> initialize({required String appId});
}
