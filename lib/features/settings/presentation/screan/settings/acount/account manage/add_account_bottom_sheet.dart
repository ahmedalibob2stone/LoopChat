import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/routes/page_routes.dart';
import '../../../../../../status/presentation/viewmodel/log-out_viewmodel.dart';
import '../../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../provider/account/account manage/vm/provider.dart';


class AddAccountBottomSheet extends ConsumerWidget {
  const AddAccountBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final logout = ref.watch(logoutViewModelProvider );

    final currentUserAsync = ref.watch(currentUserStreamProvider );
    final accountsAsync = ref.watch(accountManagerViewModelProvider);

    return currentUserAsync.when(
      data: (currentUser) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'information current account',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(currentUser!.profile),
              ),
              const SizedBox(height: 10),
              Text(currentUser.name, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 5),
              Text(currentUser.phoneNumber, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async{
                await logout.signOut();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  PageRouter.LoginScrean,
                      (route) => false,
                );
               // ref.read(accountManagerViewModelProvider.notifier).addAccount(currentUser);
             //   Navigator.pushNamed(context, PageRouter.LoginScrean);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.kkPrimaryColor,
                elevation: 3,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "Add Account",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),


              const Divider(),
              const SizedBox(height: 10),

              // عنوان قائمة الحسابات الأخرى
              const Text(
                'Other accounts',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: accountsAsync.when(
                  data: (accounts) {
                    if (accounts.isEmpty) {
                      return const Center(child: Text('No other accounts'));
                    }
                    return ListView.builder(
                      itemCount: accounts.length,
                      itemBuilder: (context, index) {
                        final user = accounts[index];
                        return ListTile(
                          leading:

                            CircleAvatar(
                              backgroundColor: const Color(0xFFE0E0E0),
                              backgroundImage:user.profile.isNotEmpty
                                  ? CachedNetworkImageProvider(user.profile)
                                  : null,
                              child: user.profile.isEmpty
                                  ? const Icon(Icons.person, size: 50, color: Colors.white)
                                  : null,
                            ),
                          title: Text(user.name),
                          subtitle: Text(user.phoneNumber),
                          onTap: () async {
                            await ref.read(accountManagerViewModelProvider.notifier).switchAccount(user.uid);
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('حدث خطأ: $e')),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('حدث خطأ: $e')),
    );
  }
}
