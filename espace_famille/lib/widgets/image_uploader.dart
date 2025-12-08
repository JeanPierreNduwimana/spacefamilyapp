import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploader {
  static Image? uploadedImage;

  static Future<File?> getImage() async {
    ImagePicker picker = ImagePicker();
    XFile? pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage == null) {
      return null;
    }

    String? imagePath = pickedImage.path;

    if (imagePath != "") {
      return File(imagePath);
    }
    return null;
  }

  // this function uses StateSetter as a parameter to rebuild when the imageToUpload is null.
  static void removeImage(StateSetter setState) {
    uploadedImage = null;
    setState(() {});
  }
}
