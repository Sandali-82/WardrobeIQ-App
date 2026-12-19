import 'dart:io';
import 'api_service.dart';
import 'cloudinary_service.dart';
import 'photo_picker.dart';

abstract class ImageUploader {
  static ImageUploader instance = _CloudinaryImageUploader();

  Future<String> upload(PickedPhoto photo);
}

class _CloudinaryImageUploader implements ImageUploader {
  @override
  Future<String> upload(PickedPhoto photo) async {
    final signature =
        await ApiService.instance.createCloudinaryUploadSignature();

    return CloudinaryService.uploadImage(
      File(photo.path),
      signature: signature,
    );
  }
}