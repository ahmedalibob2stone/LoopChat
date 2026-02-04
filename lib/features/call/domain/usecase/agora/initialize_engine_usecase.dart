
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import '../../repository/agora_repository.dart';

class InitializeEngineUseCase {
  final AgoraRepository repository;

  InitializeEngineUseCase(this.repository);

  Future<RtcEngine> execute({required String appId}) {
    return repository.initialize(appId: appId);
  }
}
