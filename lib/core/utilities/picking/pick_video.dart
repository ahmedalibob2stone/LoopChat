import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PickVideo{
  void ShowSnakBar({ required String content,required BuildContext context}){
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:Text(content),
    ));


  }
  Future<File?> pickVideoFromGallery() async {
    File? Vidoe;
    try {
      final pickedVideo =
      await ImagePicker().pickVideo(source:ImageSource.gallery);

      if (pickedVideo != null) {
        Vidoe = File(pickedVideo.path);
      }
    } catch (e) {
    }
    return Vidoe;
  }

}