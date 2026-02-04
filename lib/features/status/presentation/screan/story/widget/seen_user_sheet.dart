import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../provider/viewmodel/story/story_status_viewmodel_provider.dart';
import '../../../state/story/story_status_state.dart';

class SeenUsersSheet extends ConsumerWidget {
  const SeenUsersSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vmState = ref.watch(storyViewModelProvider);

    return DraggableScrollableSheet(
      expand: false,
      minChildSize: 0.3,
      maxChildSize: 0.8,
      initialChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: vmState.seenUsers.when(
            data: (users) {
              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (_, index) {
                  final user = users[index];
                  return ListTile(
                    leading:
                    CircleAvatar(

                      backgroundColor: const Color(0xFFE0E0E0),
                      backgroundImage:user.profile.isNotEmpty
                          ? CachedNetworkImageProvider(user.profile)
                          : null,
                      child: user.profile.isEmpty
                          ? const Icon(Icons.person, size: 30, color: Colors.white)
                          : null,
                    ),
                    title: Text(user.name, style: const TextStyle(color: Colors.white)),
                    subtitle: Text(user.phoneNumber,
                        style: const TextStyle(color: Colors.white70)),
                  );
                },
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (e, _) => Center(
              child: Text("error: $e", style: const TextStyle(color: Colors.red)),
            ),
          )
        );
      },
    );
  }
}
