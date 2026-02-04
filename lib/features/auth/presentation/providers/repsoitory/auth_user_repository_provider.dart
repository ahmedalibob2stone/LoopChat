
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/ repositories/auth_api_repository_impl.dart';
import '../../../domain/repositories/auth_api_repository.dart';
import '../datasorce/auth_api_datasorce_provider.dart';

final authRepositoryProvider = Provider<IAuthApiRepository>((ref) {
  final apiDataSource = ref.watch(authApiDataSourceProvider);
  return AuthApiRepositoryImpl(apiDataSource);
});
