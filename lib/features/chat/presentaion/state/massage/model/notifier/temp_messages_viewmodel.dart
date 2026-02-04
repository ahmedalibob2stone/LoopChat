import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../temp/temp_massage_entity.dart';

class TempMessageNotifier extends StateNotifier<List<TempMessage>> {
  TempMessageNotifier() : super([]);

  void addTempMessage(TempMessage message) {
    state = [...state, message];
  }

  void updateProgress(String tempId, double progress) {
    state = state.map((msg) {
      if (msg.id == tempId) {
        return msg.copyWith(progress: progress);
      }
      return msg;
    }).toList();
  }

  void markUploadComplete(String tempId) {
    state = state.map((msg) {
      if (msg.id == tempId) {
        return msg.copyWith(isUploaded: true, progress: 1.0);
      }
      return msg;
    }).toList();
  }

  void markAsSent(String tempId, String serverMessageId) {
    state = state.map((msg) {
      if (msg.id == tempId) {
        return msg.copyWith(
          isSentToServer: true,
          serverMessageId: serverMessageId,
        );
      }
      return msg;
    }).toList();
  }

  void replaceWithServerMessage(String serverMessageId) {
    state = state.map((msg) {
      if (msg.serverMessageId == serverMessageId) {
        return msg.copyWith(isSentToServer: true);
      }
      return msg;
    }).toList();
  }

  void updateFile(String tempId, {File? file, String? uploadedUrl}) {
    state = state.map((msg) {
      if (msg.id == tempId) {
        return msg.copyWith(
          file: file ?? msg.file,
          uploadedUrl: uploadedUrl ?? msg.uploadedUrl,
        );
      }
      return msg;
    }).toList();
  }

  void removeTempMessage(String tempId) {
    state = state.where((msg) => msg.id != tempId).toList();
  }
}
