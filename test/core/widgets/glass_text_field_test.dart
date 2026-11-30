import 'package:flutter/material.dart';
import 'package:flutter_app/core/widgets/glass_text_field.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const labelText = 'Email';

  Future<void> pumpField(
    WidgetTester tester, {
    FocusNode? focusNode,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(useMaterial3: true),
        home: Scaffold(
          body: GlassTextField(
            controller: TextEditingController(),
            focusNode: focusNode,
            labelText: labelText,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool labelIsVisible(WidgetTester tester) {
    final finder = find.text(labelText);
    if (finder.evaluate().isEmpty) {
      return false;
    }
    final renderBox = tester.renderObject<RenderBox>(finder);
    if (!renderBox.hasSize || renderBox.size.isEmpty) {
      return false;
    }
    if (renderBox.attached && !renderBox.paintBounds.isEmpty) {
      final context = tester.element(finder);
      final style = DefaultTextStyle.of(context).style;
      final color = style.color;
      if (color != null && color.a == 0) {
        return false;
      }
    }
    return true;
  }

  testWidgets('shows the label when the field is unfocused', (
    tester,
  ) async {
    await pumpField(tester);

    expect(labelIsVisible(tester), isTrue);
  });

  testWidgets('keeps the label visible when the field gains focus', (
    tester,
  ) async {
    await pumpField(tester);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    expect(labelIsVisible(tester), isTrue);
  });

  testWidgets('keeps the label visible while typing', (tester) async {
    await pumpField(tester);

    await tester.enterText(find.byType(TextField), 'jane@example.com');
    await tester.pumpAndSettle();

    expect(labelIsVisible(tester), isTrue);
  });

  testWidgets('uses the provided focus node', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await pumpField(tester, focusNode: focusNode);

    focusNode.requestFocus();
    await tester.pumpAndSettle();

    expect(focusNode.hasFocus, isTrue);
    expect(labelIsVisible(tester), isTrue);
  });

  testWidgets('disposes an internally created focus node', (tester) async {
    await pumpField(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
