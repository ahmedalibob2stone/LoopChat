import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/block/is_user_blocked_provider.dart';
import '../../provider/block/vm/viewmodel_provider.dart';

class BlockToggleButton extends ConsumerStatefulWidget {
  final String otherUserId;

  const BlockToggleButton({
    Key? key,
    required this.otherUserId,
  }) : super(key: key);

  @override
  ConsumerState<BlockToggleButton> createState() => _BlockToggleButtonState();
}

class _BlockToggleButtonState extends ConsumerState<BlockToggleButton> {
  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(blockUserViewModelProvider.notifier);
    final state = ref.watch(blockUserViewModelProvider);

    final isBlockedAsync = ref.watch(isUserBlockedProvider(widget.otherUserId));

    return isBlockedAsync.when(
        data: (isBlocked) {
          return SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isBlocked ? Colors.green : Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                shadowColor: Colors.grey.withOpacity(0.4),
              ),
              onPressed: (state.isLoading)
                  ? null
                  : () async {
                vm.clearMessage();

                if (isBlocked) {
                  await vm.unblockUser(blockedUserId: widget.otherUserId);
                } else {
                  await vm.blockUser(blockedUserId: widget.otherUserId);
                }
              },
              child: state.isLoading
                  ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
                  : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isBlocked ? Icons.lock_open : Icons.block,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isBlocked ? 'Unblock' : 'Block',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );

        },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const SizedBox.shrink(),


    );
  }
        }
