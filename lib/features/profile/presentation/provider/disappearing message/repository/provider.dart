import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repository/disappearing message/disappearing_message_repository_impl.dart';
import '../datasorce/prvider.dart';

final disappearingMessageRepositoryProvider = Provider<DisappearingMessageRepositoryImpl>((ref) {
  final dataSource = ref.read(disappearingMessageDataSourceProvider);
  return DisappearingMessageRepositoryImpl(dataSource);
});