import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repositories/status/user_status_repository.dart';
import '../../datesorce/status/provider.dart';

final userStatusRepositoryProvider = Provider<UserStatusRepositoryImpl>((ref) {
  final remoteDataSource = ref.watch(userstatusRemoteDataSourceProvider);
  return UserStatusRepositoryImpl(remoteDataSource: remoteDataSource);
});
