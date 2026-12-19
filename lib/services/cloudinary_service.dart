import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/cloudinary_upload_signature.dart';

class CloudinaryService {
  static const Duration _uploadTimeout = Duration(seconds: 60);

  // Client-side convenience limit. This can be bypassed by a modified
  // client, so it is not a replacement for provider-side enforcement.
  static const int maxImageBytes = 10 * 1024 * 1024;

  static const Set<String> _supportedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

  /// Uploads an image directly to Cloudinary using a backend-generated
  /// signature. No API secret or unsigned upload preset is used here.
  static Future<String> uploadImage(
    File imageFile, {
    required CloudinaryUploadSignature signature,
    http.Client? client,
  }) async {
    _validateSignature(signature);

    if (!await imageFile.exists()) {
      throw Exception('The selected image could not be found.');
    }

    final fileLength = await imageFile.length();

    if (fileLength == 0) {
      throw Exception('The selected image is empty.');
    }

    if (fileLength > maxImageBytes) {
      throw Exception('Image must be smaller than 10 MB.');
    }

    final extension = imageFile.path
        .split('.')
        .last
        .toLowerCase();

    final allowedFormats = signature.allowedFormats
        .split(',')
        .map((format) => format.trim().toLowerCase())
        .toSet();

    if (!_supportedExtensions.contains(extension) ||
        !allowedFormats.contains(extension)) {
      throw Exception('This image format is not supported.');
    }

    final httpClient = client ?? http.Client();

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(signature.uploadUrl),
      )
        ..fields.addAll({
          'api_key': signature.apiKey,
          'timestamp': signature.timestamp.toString(),
          'signature': signature.signature,
          'public_id': signature.publicId,
          'asset_folder': signature.assetFolder,
          'allowed_formats': signature.allowedFormats,
          'overwrite': signature.overwrite.toString(),
        })
        ..files.add(
          await http.MultipartFile.fromPath(
            'file',
            imageFile.path,
          ),
        );

      // Send the image directly to Cloudinary.
      final streamedResponse = await httpClient
          .send(request)
          .timeout(_uploadTimeout);

      final response = await http.Response
          .fromStream(streamedResponse)
          .timeout(_uploadTimeout);

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception('Image upload failed. Please try again.');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception('Invalid image upload response.');
      }

      final data = Map<String, dynamic>.from(decoded);

      final returnedPublicId = data['public_id'];
      final secureUrl = data['secure_url'];

      // Ensure Cloudinary uploaded the exact asset authorized by our backend.
      if (returnedPublicId != signature.publicId) {
        throw Exception('The uploaded image could not be verified.');
      }

      if (secureUrl is! String ||
          !_isValidSecureUrl(secureUrl, signature)) {
        throw Exception('The uploaded image URL could not be verified.');
      }

      return secureUrl;
    } on TimeoutException {
      throw Exception('Image upload timed out. Please try again.');
    } on SocketException {
      throw Exception(
        'Could not connect to image storage. Check your connection and try again.',
      );
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }

  static void _validateSignature(
    CloudinaryUploadSignature signature,
  ) {
    final uploadUri = Uri.tryParse(signature.uploadUrl);

    if (uploadUri == null ||
        !uploadUri.isAbsolute ||
        uploadUri.scheme != 'https' ||
        uploadUri.host != 'api.cloudinary.com' ||
        uploadUri.port != 443 ||
        uploadUri.userInfo.isNotEmpty ||
        uploadUri.hasQuery ||
        uploadUri.hasFragment ||
        uploadUri.path !=
            '/v1_1/${signature.cloudName}/image/upload') {
      throw Exception('Invalid upload authorization response.');
    }

    if (signature.cloudName.isEmpty ||
        signature.apiKey.isEmpty ||
        signature.signature.isEmpty ||
        signature.timestamp <= 0 ||
        signature.overwrite ||
        signature.allowedFormats != 'jpg,jpeg,png,webp') {
      throw Exception('Invalid upload authorization response.');
    }

    final publicIdParts = signature.publicId.split('/');

    if (publicIdParts.length != 3 ||
        publicIdParts[0] != 'wardrobe' ||
        publicIdParts[1].isEmpty ||
        !RegExp(r'^[0-9a-fA-F]{32}$')
            .hasMatch(publicIdParts[2])) {
      throw Exception('Invalid upload authorization response.');
    }

    if (signature.assetFolder !=
        '${publicIdParts[0]}/${publicIdParts[1]}') {
      throw Exception('Invalid upload authorization response.');
}
  }

  static bool _isValidSecureUrl(
    String secureUrl,
    CloudinaryUploadSignature signature,
  ) {
    final uri = Uri.tryParse(secureUrl);

    if (uri == null ||
        !uri.isAbsolute ||
        uri.scheme != 'https' ||
        uri.host != 'res.cloudinary.com' ||
        uri.port != 443 ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return false;
    }

    final segments = uri.pathSegments;

    if (segments.length < 6 ||
        segments[0] != signature.cloudName ||
        segments[1] != 'image' ||
        segments[2] != 'upload') {
      return false;
    }

    var index = 3;

    // Cloudinary delivery URLs may contain a version segment.
    if (RegExp(r'^v[0-9]+$').hasMatch(segments[index])) {
      index++;
    }

    final expectedPublicId = signature.publicId.split('/');

    if (segments.length != index + 3) {
      return false;
    }

    if (segments[index] != expectedPublicId[0] ||
        segments[index + 1] != expectedPublicId[1]) {
      return false;
    }

    final filename = segments[index + 2];
    final extensionSeparator = filename.lastIndexOf('.');

    if (extensionSeparator <= 0 ||
        extensionSeparator == filename.length - 1) {
      return false;
    }

    final filenameWithoutExtension =
        filename.substring(0, extensionSeparator);

    final extension = filename
        .substring(extensionSeparator + 1)
        .toLowerCase();

    return filenameWithoutExtension == expectedPublicId[2] &&
        _supportedExtensions.contains(extension) &&
        signature.allowedFormats
            .split(',')
            .map((format) => format.trim().toLowerCase())
            .contains(extension);
  }
}
