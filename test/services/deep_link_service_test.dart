import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_app/services/deep_link_service.dart';

void main() {
  group('DeepLinkService.parseResetPasswordLink', () {
    test('reads the email and token from a valid reset link', () {
      final link = DeepLinkService.parseResetPasswordLink(
        Uri.parse('wardrobeiq://reset-password?email=a%2Bb%40example.com&token=abc123'),
      );

      expect(link, isNotNull);
      expect(link!.email, 'a+b@example.com');
      expect(link.token, 'abc123');
    });

    test('returns null when the token is missing', () {
      final link = DeepLinkService.parseResetPasswordLink(
        Uri.parse('wardrobeiq://reset-password?email=a%40b.com'),
      );

      expect(link, isNull);
    });

    test('returns null when the email is missing', () {
      final link = DeepLinkService.parseResetPasswordLink(
        Uri.parse('wardrobeiq://reset-password?token=abc123'),
      );

      expect(link, isNull);
    });

    test('returns null for an empty token', () {
      final link = DeepLinkService.parseResetPasswordLink(
        Uri.parse('wardrobeiq://reset-password?email=a%40b.com&token='),
      );

      expect(link, isNull);
    });

    test('returns null for other wardrobeiq links', () {
      final link = DeepLinkService.parseResetPasswordLink(
        Uri.parse('wardrobeiq://login-success?token=abc&name=X&email=a%40b.com'),
      );

      expect(link, isNull);
    });

    test('returns null for a different scheme', () {
      final link = DeepLinkService.parseResetPasswordLink(
        Uri.parse('https://reset-password?email=a%40b.com&token=abc123'),
      );

      expect(link, isNull);
    });
  });
}