import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wardrobe_app/models/cloudinary_upload_signature.dart';
import 'package:wardrobe_app/services/cloudinary_service.dart';

void main() {
  late Directory tempDir;
  late File imageFile;

  const publicId = 'wardrobe/user-123/0123456789abcdef0123456789abcdef';

  const cloudName = 'avb2kr31';

  late CloudinaryUploadSignature signature;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('cloudinary_test_');

    imageFile = File('${tempDir.path}/item.jpg')
      ..writeAsStringSync('fake image bytes');

    signature = const CloudinaryUploadSignature(
      cloudName: cloudName,
      apiKey: 'test-api-key',
      uploadUrl: 'https://api.cloudinary.com/v1_1/avb2kr31/image/upload',
      timestamp: 1790000000,
      signature: 'test-signature',
      publicId: publicId,
      assetFolder: 'wardrobe/user-123',
      allowedFormats: 'jpg,jpeg,png,webp',
      overwrite: false,
    );
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  String validSecureUrl() =>
      'https://res.cloudinary.com/$cloudName/image/upload/'
      'v1234567890/$publicId.jpg';

  http.Response success({String? returnedPublicId, String? secureUrl}) {
    return http.Response(
      jsonEncode({
        'public_id': returnedPublicId ?? publicId,
        'secure_url': secureUrl ?? validSecureUrl(),
        'format': 'jpg',
      }),
      200,
    );
  }

  group('CloudinaryService.uploadImage', () {
    test('posts a signed multipart request to Cloudinary', () async {
      final requests = <http.Request>[];

      final client = MockClient((request) async {
        requests.add(request);
        return success();
      });

      await CloudinaryService.uploadImage(
        imageFile,
        signature: signature,
        client: client,
      );

      final request = requests.single;

      expect(request.method, 'POST');
      expect(request.url.toString(), signature.uploadUrl);
      expect(
        request.headers['content-type'],
        startsWith('multipart/form-data'),
      );
    });

    test('sends all signed parameters and the image file', () async {
      final requests = <http.Request>[];

      final client = MockClient((request) async {
        requests.add(request);
        return success();
      });

      await CloudinaryService.uploadImage(
        imageFile,
        signature: signature,
        client: client,
      );

      final body = latin1.decode(requests.single.bodyBytes);

      expect(body, contains('name="api_key"'));
      expect(body, contains('test-api-key'));

      expect(body, contains('name="timestamp"'));
      expect(body, contains('1790000000'));

      expect(body, contains('name="signature"'));
      expect(body, contains('test-signature'));

      expect(body, contains('name="public_id"'));
      expect(body, contains(publicId));

      expect(body, contains('name="asset_folder"'));
      expect(body, contains('wardrobe/user-123'));

      expect(body, contains('name="allowed_formats"'));
      expect(body, contains('jpg,jpeg,png,webp'));

      expect(body, contains('name="overwrite"'));
      expect(body, contains('false'));

      expect(body, contains('name="file"'));
      expect(body, contains('filename="item.jpg"'));
      expect(body, contains('fake image bytes'));

      expect(body, isNot(contains('upload_preset')));
    });

    test('returns the validated secure image URL', () async {
      final client = MockClient((_) async => success());

      final url = await CloudinaryService.uploadImage(
        imageFile,
        signature: signature,
        client: client,
      );

      expect(url, validSecureUrl());
    });

    test('rejects a response with a different public ID', () async {
      final client = MockClient(
        (_) async => success(
          returnedPublicId:
              'wardrobe/another-user/0123456789abcdef0123456789abcdef',
        ),
      );

      await expectLater(
        CloudinaryService.uploadImage(
          imageFile,
          signature: signature,
          client: client,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('rejects a secure URL from an unexpected host', () async {
      final client = MockClient(
        (_) async => success(
          secureUrl:
              'https://res.cloudinary.com.evil.com/$cloudName/image/upload/$publicId.jpg',
        ),
      );

      await expectLater(
        CloudinaryService.uploadImage(
          imageFile,
          signature: signature,
          client: client,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('rejects an empty image file', () async {
      final emptyFile = File('${tempDir.path}/empty.jpg')..writeAsBytesSync([]);

      final client = MockClient((_) async => success());

      await expectLater(
        CloudinaryService.uploadImage(
          emptyFile,
          signature: signature,
          client: client,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('rejects an unsupported image extension', () async {
      final unsupportedFile = File('${tempDir.path}/item.gif')
        ..writeAsBytesSync([1, 2, 3]);

      final client = MockClient((_) async => success());

      await expectLater(
        CloudinaryService.uploadImage(
          unsupportedFile,
          signature: signature,
          client: client,
        ),
        throwsA(isA<Exception>()),
      );
    });

    for (final status in [400, 500]) {
      test('throws a friendly error when upload returns $status', () async {
        final client = MockClient(
          (_) async => http.Response('{"error":{"message":"bad"}}', status),
        );

        await expectLater(
          CloudinaryService.uploadImage(
            imageFile,
            signature: signature,
            client: client,
          ),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              'Exception: Image upload failed. Please try again.',
            ),
          ),
        );
      });
    }
  });
}
