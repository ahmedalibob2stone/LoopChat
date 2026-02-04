
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';


class PickImages {
  PickImage(ImageSource source) async {
    final ImagePicker _ImagePicker = ImagePicker();

    XFile? _file = await _ImagePicker.pickImage(source: source);
    if (_file != null) {
      return await _file.readAsBytes();
    }
    else {
      print("no Image selected");
    }
  }

  Future<File?> pickImageFromGallery() async {
    File? image;
    try {
      final pickedImage =
      await ImagePicker().pickImage(source: ImageSource.gallery);

      if (pickedImage != null) {
        image = File(pickedImage.path);
      }
    } catch (e) {}
    return image;
  }

  Future<File?> tackImage(BuildContext context) async {
    File? image;
    try {
      final pickedImage =
      await ImagePicker().pickImage(source: ImageSource.camera);

      if (pickedImage != null) {
        image = File(pickedImage.path);
      }
    } catch (e) {
      ShowSnakBar(context: context, content: e.toString());
    }
    return image;
  }

  void ShowSnakBar({ required String content, required BuildContext context}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(content),
    ));
  }
}