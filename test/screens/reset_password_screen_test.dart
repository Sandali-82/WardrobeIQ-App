import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wardrobe_app/repositories/auth_repository.dart';
import 'package:wardrobe_app/screens/login_screen.dart';
import 'package:wardrobe_app/screens/reset_password_screen.dart';
import '../helpers/mock_auth_repository.dart';

void main() {
  late MockAuthRepository authRepo;

  setUp(() {
    authRepo = MockAuthRepository();
    AuthRepository.instance = authRepo;
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: ResetPasswordScreen(email: 'a@b.com', token: 'token-123'),
    ));
  }

  Future<void> submit(WidgetTester tester, {String newPassword = 'new-password', String? confirm}) async {
    await tester.enterText(find.byType(TextFormField).first, newPassword);
    await tester.enterText(find.byType(TextFormField).last, confirm ?? newPassword);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Reset Password'));
    await tester.pump();
  }

  void stubReset() {
    when(() => authRepo.resetPassword(
          email: any(named: 'email'),
          token: any(named: 'token'),
          newPassword: any(named: 'newPassword'),
        )).thenAnswer((_) async {});
  }

  void verifyNeverReset() {
    verifyNever(() => authRepo.resetPassword(
          email: any(named: 'email'),
          token: any(named: 'token'),
          newPassword: any(named: 'newPassword'),
        ));
  }

  testWidgets('shows which account the password is being reset for', (tester) async {
    await pumpScreen(tester);

    expect(find.textContaining('a@b.com'), findsOneWidget);
  });

  testWidgets('shows required errors and does not call the repository when the form is empty',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Reset Password'));
    await tester.pump();

    expect(find.text('Password is required'), findsOneWidget);
    verifyNeverReset();
  });

  testWidgets('rejects a password shorter than 6 characters', (tester) async {
    await pumpScreen(tester);

    await submit(tester, newPassword: 'abc');

    expect(find.text('At least 6 characters'), findsOneWidget);
    verifyNeverReset();
  });

  testWidgets('rejects a confirmation that does not match', (tester) async {
    await pumpScreen(tester);

    await submit(tester, newPassword: 'new-password', confirm: 'different-one');

    expect(find.text('Passwords do not match'), findsOneWidget);
    verifyNeverReset();
  });

    testWidgets('sends the email, token and new password from the link', (tester) async {
    stubReset();
    await pumpScreen(tester);

    await submit(tester);
    await tester.pump(); // let the async call finish
    await tester.pump(const Duration(milliseconds: 500)); // let the dialog open

    verify(() => authRepo.resetPassword(
          email: 'a@b.com',
          token: 'token-123',
          newPassword: 'new-password',
        )).called(1);
  });

  testWidgets('shows a success dialog and then returns to the login screen', (tester) async {
    stubReset();
    await pumpScreen(tester);

    await submit(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Password updated'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ResetPasswordScreen), findsNothing);
  });

  testWidgets('shows the backend error and stays on the screen when the link is invalid',
      (tester) async {
    when(() => authRepo.resetPassword(
          email: any(named: 'email'),
          token: any(named: 'token'),
          newPassword: any(named: 'newPassword'),
        )).thenAnswer((_) async => throw Exception('This password reset link is invalid or has expired.'));
    await pumpScreen(tester);

    await submit(tester);
    await tester.pumpAndSettle();

    expect(find.text('This password reset link is invalid or has expired.'), findsOneWidget);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
  });

  testWidgets('shows a spinner while the request is in flight, then hides it', (tester) async {
    final completer = Completer<void>();
    when(() => authRepo.resetPassword(
          email: any(named: 'email'),
          token: any(named: 'token'),
          newPassword: any(named: 'newPassword'),
        )).thenAnswer((_) => completer.future);
    await pumpScreen(tester);

    await submit(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.completeError(Exception('boom'));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}