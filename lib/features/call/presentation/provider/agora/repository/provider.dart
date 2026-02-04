import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repository/agora_repository_impl.dart';
import '../../../../domain/repository/agora_repository.dart';
import '../datasorce/provider.dart';

final agoraRepositoryProvider = Provider<AgoraRepository>((ref) {
  final dataSource = ref.read(agoraRemoteDataSourceProvider);
  return AgoraRepositoryImpl(dataSource: dataSource);
});
