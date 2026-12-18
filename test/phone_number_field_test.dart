import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insol8_mobile/utils/phone_number.dart';
import 'package:insol8_mobile/widgets/auth/phone_number_field.dart';
import 'package:insol8_mobile/widgets/error_banner.dart';

/// The visible message under the field. The field's own inline error is drawn
/// at size 0 and stays in the tree, so a plain text finder would count it.
Finder _banner(String message) =>
    find.descendant(of: find.byType(ErrorBanner), matching: find.text(message));

void main() {
  testWidgets('sign-up style field shows the Smart/TNT notice and blocks it', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: PhoneNumberField(
              controller: controller,
              validator: (value) =>
                  (value ?? '').isEmpty ? 'Enter your mobile number.' : null,
              blockSmartNetwork: true,
            ),
          ),
        ),
      ),
    );

    // Shown as soon as a Smart/TNT prefix is typed, before any submit.
    await tester.enterText(find.byType(TextFormField), '918');
    await tester.pump();
    expect(_banner(smartNetworkUnsupportedMessage), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);

    // A Globe number clears it and passes.
    await tester.enterText(find.byType(TextFormField), '9171234567');
    await tester.pump();
    // The earlier submit's message clears on the following frame.
    await tester.pump();
    expect(_banner(smartNetworkUnsupportedMessage), findsNothing);
    expect(formKey.currentState!.validate(), isTrue);

    // Other errors appear under the row too, once.
    await tester.enterText(find.byType(TextFormField), '');
    formKey.currentState!.validate();
    await tester.pump();
    await tester.pump();
    expect(_banner('Enter your mobile number.'), findsOneWidget);
  });

  testWidgets('keeps the keyboard open while errors come and go', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            // As on sign-up: an unfinished number is an error on every digit.
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: PhoneNumberField(
              controller: controller,
              validator: (value) =>
                  (value ?? '').length < 12 ? 'Enter a valid number.' : null,
              blockSmartNetwork: true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextFormField));
    await tester.pump();
    final field = tester.state(find.byType(EditableText));

    // 918 also brings up the Smart/TNT notice; 917 takes it away again.
    for (final text in ['9', '91', '918', '91', '917', '9171', '9171234567']) {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue, reason: 'after "$text"');
      expect(
        tester.state(find.byType(EditableText)),
        same(field),
        reason: 'the field was rebuilt from scratch after "$text"',
      );
    }
    expect(controller.text, '917 123 4567');
  });
}
