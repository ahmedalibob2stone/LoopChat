
import 'dart:io';

class UploadFileTo{

  Future<String> uploadFile(File file, Function(double) onProgress) async {
    const totalChunks = 100;
    for (int i = 1; i <= totalChunks; i++) {
      await Future.delayed(const Duration(milliseconds: 20));
      onProgress(i / totalChunks);
    }
    return file.path;
  }

}