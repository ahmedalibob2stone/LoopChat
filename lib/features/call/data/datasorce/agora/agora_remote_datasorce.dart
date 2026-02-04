import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
class AgoraRemoteDataSource {
  final String baseUrl;

  AgoraRemoteDataSource({required this.baseUrl});
  RtcEngine? _engine;

  Future<RtcEngine> initialize({required String appId}) async {
    _engine = createAgoraRtcEngine();
    await _engine!.initialize(RtcEngineContext(appId: appId));
    return _engine!;
  }

  RtcEngine get engine {
    if (_engine == null) throw Exception("Agora engine not initialized");
    return _engine!;
  }


  Future<void> joinChannel({
    required String token,
    required String channelId,
    required int uid,
    required bool isVideo,
  }) async {
    if (_engine == null) throw Exception("Engine not initialized");


    await _engine!.joinChannel(
      token: token,
      channelId: channelId,
      uid: uid,
      options: const ChannelMediaOptions(),
    );
  }

  Future<void> leaveChannel() async {
    await _engine?.leaveChannel();
  }

  Future<void> release() async {
    await _engine?.release();
    _engine = null;
  }

  void registerEventHandlers({
    required void Function(int uid)? onUserJoined,
    required void Function(int uid)? onUserOffline,
    required void Function(int uid)? onJoinSuccess,
    required void Function(String error)? onError,
  }) {
    if (_engine == null) throw Exception("Engine not initialized");

    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          if (connection.localUid != null) onJoinSuccess?.call(connection.localUid!);
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          if (remoteUid != null) onUserJoined?.call(remoteUid);
        },
        onUserOffline: (connection, remoteUid, reason) {
          if (remoteUid != null) onUserOffline?.call(remoteUid);
        },
        onError: (errorCode, msg) {
          onError?.call("Error $errorCode: $msg");
        },
      ),
    );
  }
  @override
  Future<String> getAgoraToken({required String channelId, required int uid}) async {
    final url = Uri.parse('$baseUrl/agora/get-token?channelId=$channelId&uid=$uid');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['token'];
    } else {
      throw Exception('Failed to fetch Agora token');
    }
  }
}
