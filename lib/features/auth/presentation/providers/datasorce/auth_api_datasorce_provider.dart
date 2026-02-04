import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/ datasources/auth_api_datasorce.dart';

final authApiDataSourceProvider = Provider<AuthApiDataSource>((ref) {
  final String baseUrl = 'https://lopechat.onrender.com';

  return AuthApiDataSource( baseUrl: baseUrl);
});
