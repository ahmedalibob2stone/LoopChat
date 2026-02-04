import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/status/presentation/screan/upload/upload_status_screan.dart';



class SelectStatusScreen extends ConsumerWidget {
  final File file;

  const SelectStatusScreen({Key? key, required this.file}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: UploadStatusScrean(file: file),
    );
  }
}
