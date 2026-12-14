import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wardrobe_app/repositories/auth_repository.dart';
import 'package:wardrobe_app/screens/forgot_password_screen.dart';
import '../helpers/mock_auth_repository.dart';

void main() {
  late MockAuthRepository authRepo;

  setUp(() {
    authRepo = MockAuthRepository();
    AuthRepository.instance = authRepo;
  });

  Future<void> pumpScreen(WidgetTester tester, {String? initialEmail}) async {
    await tester.pumpWidget(MaterialApp(home: ForgotPasswordScreen(initialEmail: initialEmail)));
  }

  Future<void> submit(WidgetTester tester, String email) async {
    await tester.enterText(find.byType(TextFormField), email);
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
  }

  testWidgets('prefills the email passed in from the login screen', (tester) async {
    await pumpScreen(tester, initialEmail: 'a@b.com');

    expect(find.text('a@b.com'), findsOneWidget);
  });

  testWidgets('shows a required error and does not call the repository when the email is empty',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    verifyNever(() => authRepo.forgotPassword(any()));
  });

  testWidgets('rejects an email without an @', (tester) async {
    await pumpScreen(tester);

    await submit(tester, 'not-an-email');

    expect(find.text('Enter a valid email'), findsOneWidget);
    verifyNever(() => authRepo.forgotPassword(any()));
  });

  testWidgets('sends the trimmed email and shows the confirmation message', (tester) async {
    when(() => authRepo.forgotPassword(any())).thenAnswer((_) async {});
    await pumpScreen(tester);

    await submit(tester, '  a@b.com  ');
    await tester.pumpAndSettle();

    verify(() => authRepo.forgotPassword('a@b.com')).called(1);
    expect(find.textContaining('password reset link has been sent'), findsOneWidget);
  });

  testWidgets('shows the error message when the request fails', (tester) async {
    when(() => authRepo.forgotPassword(any()))
        .thenAnswer((_) async => throw Exception('Couldn\'t connect to the server.'));
    await pumpScreen(tester);

    await submit(tester, 'a@b.com');
    await tester.pumpAndSettle();

    expect(find.text('Couldn\'t connect to the server.'), findsOneWidget);
    expect(find.textContaining('password reset link has been sent'), findsNothing);
  });

  testWidgets('shows a spinner while the request is in flight, then hides it', (tester) async {
    final completer = Completer<void>();
    when(() => authRepo.forgotPassword(any())).thenAnswer((_) => completer.future);
    await pumpScreen(tester);

    await submit(tester, 'a@b.com');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}