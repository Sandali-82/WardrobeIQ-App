import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_app/widgets/password_field.dart';

void main() {
  late TextEditingController controller;

  setUp(() {
    controller = TextEditingController(text: 'secret');
  });

  tearDown(() {
    controller.dispose();
  });

  Widget wrap({String? Function(String?)? validator}) {
    return MaterialApp(
      home: Scaffold(
        body: Form(
          child: PasswordField(
            controller: controller,
            labelText: 'Password',
            validator: validator,
          ),
        ),
      ),
    );
  }

  EditableText editable(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText));

  testWidgets('hides the password by default', (tester) async {
    await tester.pumpWidget(wrap());

    expect(editable(tester).obscureText, isTrue);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);
  });

  testWidgets('shows the password after tapping the eye icon', (tester) async {
    await tester.pumpWidget(wrap());

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(editable(tester).obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsNothing);
  });

  testWidgets('hides the password again after a second tap', (tester) async {
    await tester.pumpWidget(wrap());

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();

    expect(editable(tester).obscureText, isTrue);
  });

  testWidgets('keeps the typed text when the visibility is toggled',
      (tester) async {
    await tester.pumpWidget(wrap());

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(controller.text, 'secret');
  });

  testWidgets('shows the label and updates the tooltip with the state',
      (tester) async {
    await tester.pumpWidget(wrap());

    expect(find.text('Password'), findsOneWidget);
    expect(find.byTooltip('Show password'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('runs the validator and shows its error message',
      (tester) async {
    controller.text = '';
    await tester.pumpWidget(wrap(
      validator: (value) =>
          (value == null || value.isEmpty) ? 'Password is required' : null,
    ));

    final form = tester.state<FormState>(find.byType(Form));
    expect(form.validate(), isFalse);
    await tester.pump();

    expect(find.text('Password is required'), findsOneWidget);
  });
}