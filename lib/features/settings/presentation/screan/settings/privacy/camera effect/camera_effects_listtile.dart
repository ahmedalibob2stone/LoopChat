import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../provider/privacy/camera effect/vm/camera_affects_viewmodel_provider.dart';

class CameraEffectsListTile extends ConsumerWidget {
  const CameraEffectsListTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cameraEffectsViewModelProvider);
    final vm = ref.read(cameraEffectsViewModelProvider.notifier);

    return ListTile(
      // Remove onTap so the BottomSheet doesn't open when tapping the ListTile
      leading: Icon(Icons.face_retouching_natural, color: Colors.green),
      title: Text("Camera Effects", style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("Enhance your camera experience with filters and stickers."),
      trailing: Switch(
        value: state.isEnabled,
        onChanged: (value) async {
          if (!value) {
            // Disable confirmation
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: Text("Disable Camera Effects?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                content: Text("You will not be able to use effects in the camera or video calls."),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
                  TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Disable")),
                ],
              ),
            );

            if (confirm == true) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => Center(child: CircularProgressIndicator()),
              );
              await vm.setStatus(false);
              Navigator.pop(context); // Close loading dialog
            }
          } else {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => Center(child: CircularProgressIndicator()),
            );
            await vm.setStatus(true);
            Navigator.pop(context);

            showCameraEffectsBottomSheet(context, ref);
          }
        },
      ),
    );
  }
}

void showCameraEffectsBottomSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return Consumer(builder: (context, ref, _) {
        final state = ref.watch(cameraEffectsViewModelProvider);
        final vm = ref.read(cameraEffectsViewModelProvider.notifier);

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.tag_faces, size: 30, color: Colors.green),
                  SizedBox(width: 10),
                  Text("Use Camera Effects", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.lock, size: 20, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Your messages and calls remain end-to-end encrypted.",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Stay private — we provide information about how your data is used. You can disable effects later from settings.",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!state.isEnabled) {
                    // Turn on the switch
                    await vm.setStatus(true);
                    Navigator.pop(context);
                  }
                },
                child: Text("Continue"),
              ),
              SizedBox(height: 8),
              if (state.isEnabled)
                SwitchListTile(
                  title: Text("Enable Camera Effects"),
                  value: state.isEnabled,
                  onChanged: (value) async {
                    if (!value) {
                      // Show disable confirmation dialog
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text("Disable Camera Effects?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          content: Text(
                            "You will not be able to use the effect in the camera and video calls.",
                            style: TextStyle(color: Colors.red),
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Disable")),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await vm.setStatus(false);
                      }
                    } else {
                      await vm.setStatus(true);
                    }
                  },
                ),
              if (state.isLoading)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        );
      });
    },
  );
}
