import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/datasorce/agora/agora_remote_datasorce.dart';


final agoraRemoteDataSourceProvider = Provider<AgoraRemoteDataSource>((ref) {
  const baseUrl = "https://lopechat.onrender.com";
  return AgoraRemoteDataSource(baseUrl: baseUrl);
});
