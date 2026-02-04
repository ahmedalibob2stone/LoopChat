import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../../../core/routes/page_routes.dart';
import '../../../../../../user/presentation/provider/stream_provider/stream_providers.dart';

class ProfileHeaderWidget extends ConsumerWidget {
  const ProfileHeaderWidget({super.key});


  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final userAsync = ref.watch(currentUserStreamProvider);

    return userAsync.when(
      data: (user) {
        if (user == null) {
          return const Text('لم يتم العثور على بيانات المستخدم');
        }
        return InkWell(
          onTap: () {
            Navigator.of(context).pushNamed(PageRouter.Edit_Profile);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: user.profile.isNotEmpty
                      ? CachedNetworkImageProvider(user.profile)
                      : const AssetImage('assets/images/user.png') as ImageProvider,
                  backgroundColor:const Color(0xFFE0E0E0),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(user.statu, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                const Icon(Icons.qr_code, color: Colors.teal),
              ],
            ),
          ),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text('خطأ: $err'),
      ),
    );  }
}
