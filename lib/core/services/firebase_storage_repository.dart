import 'dart:io';


import 'package:firebase_storage/firebase_storage.dart';
class FirebaseStorageRepository{
  final FirebaseStorage firebasestorage;

  FirebaseStorageRepository({
    required this.firebasestorage
  });
  Future<String>storeFiletofirstorage(String ref,File file)async{

    UploadTask uploadTask = firebasestorage.ref().child(ref).putFile(file);
    TaskSnapshot snap = await uploadTask;
    String downloadUrl = await snap.ref.getDownloadURL();
    return downloadUrl;
  }
  Future<void> deleteFileFromStorage(String ref) async {
    try {
      await firebasestorage.ref().child(ref).delete();
    } catch (e) {
      rethrow;
    }
  }

}