import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../provider/report/vm/provider.dart';

class ReportDialog extends ConsumerStatefulWidget {
  final String reportedUserId;
  final String reportedUserName;
  final VoidCallback onCancel;

  const ReportDialog({
    super.key,
    required this.reportedUserName,
    required this.reportedUserId,
    required this.onCancel,
  });

  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  final TextEditingController _otherReasonController = TextEditingController();
  String selectedReason = 'Spam';
  String? _errorText;

  final List<String> reasons = [
    'Spam',
    'Abuse',
    'Inappropriate',
    'Other',
  ];

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    String reason;
    if (selectedReason == 'Other') {
      reason = _otherReasonController.text.trim();
      if (reason.isEmpty) {
        setState(() {
          _errorText = 'Please enter a reason.';
        });
        return;
      }
    } else {
      reason = selectedReason;
    }

    final reportVM = ref.read(reportViewModelProvider.notifier);
    await reportVM.reportUser(
      reportedUserId: widget.reportedUserId,
      reason: reason,
    );

    if (mounted) {
      final state = ref.read(reportViewModelProvider);
      if (state.successMessage != null) {
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) Navigator.of(context).pop(); // يغلق الحوار بعد النجاح
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportViewModelProvider);
    final double dialogMaxHeight = MediaQuery.of(context).size.height * 0.6;
    final double dialogMaxWidth = MediaQuery.of(context).size.width * 0.9;

    return AlertDialog(
      title: Text('Report ${widget.reportedUserName}?'),
      contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: dialogMaxHeight,
          maxWidth: dialogMaxWidth,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: LinearProgressIndicator(),
                ),
              const Text(
                'Please select a reason for reporting this user:',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedReason,
                items: reasons
                    .map(
                      (r) => DropdownMenuItem(
                    value: r,
                    child: Text(r),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedReason = value;
                      _errorText = null;
                      if (selectedReason != 'Other') {
                        _otherReasonController.clear();
                      }
                    });
                  }
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                  EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                ),
              ),
              if (selectedReason == 'Other') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otherReasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Please specify...',
                    border: const OutlineInputBorder(),
                    errorText: _errorText,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (state.errorMessage != null)
                Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              if (state.successMessage != null)
                Text(
                  state.successMessage!,
                  style: const TextStyle(color: Colors.green),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      actions: [
        TextButton(
          onPressed: widget.onCancel,
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: state.isLoading ? null : _handleSubmit,
          child: const Text('Report'),
        ),
      ],
    );
  }
}
