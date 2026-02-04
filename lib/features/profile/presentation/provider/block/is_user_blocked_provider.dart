import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/profile/presentation/provider/block/vm/viewmodel_provider.dart';

final isUserBlockedProvider =
StreamProvider.family<bool, String>((ref, otherUserId) {
  final vm = ref.watch(blockUserViewModelProvider.notifier);
  return vm.isUserBlockedMeStream(otherUserId);
});
