import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../provider/call history/call_history_viewmodel_provider.dart';
import 'call_titel_screan.dart';
import 'package:shimmer/shimmer.dart';
class CallHistoryScreen extends ConsumerWidget {
  const CallHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(callHistoryViewModelProvider);
    final vm = ref.read(callHistoryViewModelProvider.notifier);
    return Scaffold(

      body: state.isLoading
          ? _buildShimmer()
          : state.calls.isEmpty
          ? const Center(child: Text("No found calls"))
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: state.calls.length,
        itemBuilder: (_, index) {
          final call = state.calls[index];
          return CallTile(
            call: call,
            onDelete: () {
              if (call.isGroup) {
                vm.removeGroupCall(call.id);
              } else {
                vm.removeSingleCall(call.id);
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(radius: 28, backgroundColor: Colors.white),

            title: Container(
                height: 14,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 6)),
            subtitle: Container(height: 12, color: Colors.white, width: 100),
          ),
        ),
      ),
    );
  }
}
