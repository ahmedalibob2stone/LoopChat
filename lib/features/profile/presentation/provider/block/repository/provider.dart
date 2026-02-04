
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repository/block/block_user_repository_impl.dart';
import '../../../../domain/repository/block/block_user_repository.dart';
import '../datasorce/provider.dart';

final blockUserRepositoryProvider = Provider<BlockUserRepository>((ref) {
  final dataSource = ref.watch(blockDataSourceProvider);
  return BlockUserRepositoryImpl(dataSource);
});
