

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../../../app/presentation/onboarding/welcome_screen.dart';
import '../../../../../core/layout/mobile_screen_layout.dart';
import '../../provider/user_provider.dart';
import '../../provider/vm/ckeck/ckeck_user_provider.dart';
import '../../state/ckeck/check_user_state.dart';

class CheckUserScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<CheckUserState>(checkUserViewModelProvider, (previous, next) {
      if (next.isSuccess && next.user != null) {
        ref.read(cachedCurrentUserProvider.notifier).state = next.user;
      }
    });

    final state = ref.watch(checkUserViewModelProvider);
    print('CheckUserState: isLoading=${state.isLoading}, isSuccess=${state.isSuccess}, user=${state.user}');


    if (state.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (!state.isSuccess || state.user == null) {
      return const WelcomeScrean();
    } else {
      return const MobileScreenLayout();
    }

  }
}
