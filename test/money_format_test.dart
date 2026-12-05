import 'package:account_app/utility/curency_format.dart';
import 'package:account_app/widget/custom_textfiled_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Simulates typing [chars] one at a time at the end of the field.
TextEditingValue typeChars(String chars,
    [TextEditingValue start = TextEditingValue.empty]) {
  final formatter = NumericTextFormatter();
  var value = start;
  for (final char in chars.split('')) {
    final text = value.text + char;
    value = formatter.formatEditUpdate(
      value,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
  }
  return value;
}

TextEditingValue backspaceAt(TextEditingValue value, int cursor) {
  final text = value.text.replaceRange(cursor - 1, cursor, '');
  return NumericTextFormatter().formatEditUpdate(
    value,
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor - 1),
    ),
  );
}

void main() {
  group('NumericTextFormatter', () {
    test('accepts decimal amounts', () {
      expect(typeChars('10.9').text, '10.9');
      expect(typeChars('10.95').text, '10.95');
      expect(typeChars('0.5').text, '0.5');
    });

    test('groups thousands and keeps decimals', () {
      expect(typeChars('1234567.89').text, '1,234,567.89');
      expect(typeChars('1234').selection.baseOffset, '1,234'.length);
    });

    test('limits decimals to two places', () {
      expect(typeChars('10.999').text, '10.99');
    });

    test('ignores a second decimal point', () {
      expect(typeChars('10.5.5').text, '10.55');
    });

    test('leading point becomes 0.', () {
      expect(typeChars('.5').text, '0.5');
    });

    test('strips leading zeros', () {
      expect(typeChars('007').text, '7');
    });

    test('converts Arabic-Indic digits and Arabic decimal separator', () {
      expect(typeChars('١٢٣٤٫٥').text, '1,234.5');
    });

    test('decimal comma key is treated as decimal point', () {
      expect(typeChars('10,5').text, '10.5');
    });

    test('backspace over a thousands separator deletes the digit before it',
        () {
      final value = typeChars('1234');
      final result = backspaceAt(value, 2);
      expect(result.text, '234');
      expect(result.selection.baseOffset, 0);
    });

    test('clearing the field gives empty text', () {
      final value = typeChars('5');
      expect(backspaceAt(value, 1).text, '');
    });

    test('formatted text parses back to the typed amount', () {
      final text = typeChars('1234.56').text.replaceAll(',', '');
      expect(double.parse(text), 1234.56);
      expect(double.parse(typeChars('10.').text.replaceAll(',', '')), 10.0);
    });
  });

  testWidgets('money field accepts a decimal amount', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CustomCurencyFieldWidget(
            textHint: 'المبلغ', controller: controller),
      ),
    ));

    await tester.enterText(find.byType(TextFormField), '10.9');
    expect(controller.text, '10.9');

    await tester.enterText(find.byType(TextFormField), '25000.75');
    expect(controller.text, '25,000.75');

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType,
        const TextInputType.numberWithOptions(decimal: true));
  });

  group('GlobalUtitlity', () {
    test('displays up to two decimals', () {
      expect(GlobalUtitlity.formatNumberDouble(number: 10.95), '10.95');
      expect(GlobalUtitlity.formatNumberDouble(number: 10.9), '10.9');
      expect(GlobalUtitlity.formatNumberDouble(number: 1500), '1,500.0');
      expect(GlobalUtitlity.formatNumberDouble(number: -2500.5), '-2,500.5');
    });

    test('handles empty or invalid string safely', () {
      expect(GlobalUtitlity.formatNumberString(number: ''), '0.0');
      expect(GlobalUtitlity.formatNumberString(number: 'invalid'), '0.0');
      expect(GlobalUtitlity.formatNumberString(number: '1,234.56'), '1,234.56');
    });

    test('formats stored amounts for editing', () {
      expect(GlobalUtitlity.formatMoneyInput(number: 10.95), '10.95');
      expect(GlobalUtitlity.formatMoneyInput(number: 1500.0), '1,500');
    });

    test('converts calculator answers', () {
      expect(GlobalUtitlity.moneyFromCalculator('12.5'), '12.5');
      expect(GlobalUtitlity.moneyFromCalculator('3.3333333'), '3.33');
      expect(GlobalUtitlity.moneyFromCalculator('Error'), '');
    });
  });
}
