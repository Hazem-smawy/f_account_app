import 'package:account_app/constant/colors.dart';
import 'package:account_app/constant/sizes.dart';
import 'package:account_app/constant/text_styles.dart';
import 'package:account_app/controller/error_controller.dart';
import 'package:account_app/utility/curency_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextFieldWidget extends StatefulWidget {
  final String textHint;
  final Function(String)? action;
  final String? placeHolder;
  final VoidCallback? onTap;

  const CustomTextFieldWidget({
    required this.textHint,
    this.action,
    this.placeHolder = "",
    super.key,
    this.onTap,
  });

  @override
  State<CustomTextFieldWidget> createState() => _CustomTextFieldWidgetState();
}

class _CustomTextFieldWidgetState extends State<CustomTextFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: textFieldSize,
      alignment: Alignment.center,

      //padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: MyColors.containerSecondColor,
      ),
      child: TextFormField(
        initialValue: widget.placeHolder ?? "",
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
        style: MyTextStyles.subTitle.copyWith(
          color: MyColors.blackColor,
          fontWeight: FontWeight.bold,
        ),
        onChanged: (value) {
          if (widget.action != null) {
            widget.action!(value);
            CEC.errorMessage.value = "";
          }
        },
        onTap: () {
          if (widget.onTap != null) {
            widget.onTap!();
          }
        },
        decoration: InputDecoration(
            border: InputBorder.none,
            hintText: widget.textHint,
            hintStyle:
                MyTextStyles.body.copyWith(fontWeight: FontWeight.normal),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10)),
      ),
    );
  }
}

class CustomNumberFieldWidget extends StatefulWidget {
  final String textHint;
  final Function(String)? action;
  final String? placeHolder;
  final VoidCallback? onTap;

  const CustomNumberFieldWidget({
    required this.textHint,
    this.action,
    this.placeHolder = "",
    this.onTap,
    super.key,
  });

  @override
  State<CustomNumberFieldWidget> createState() =>
      _CustomNumberFieldWidgetState();
}

class _CustomNumberFieldWidgetState extends State<CustomNumberFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: textFieldSize,
      alignment: Alignment.center,
      //padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: MyColors.containerSecondColor,
      ),
      child: TextFormField(
        keyboardType: TextInputType.number,
        initialValue: widget.placeHolder ?? "",
        textAlign: TextAlign.right,
        textDirection: TextDirection.ltr,
        style: MyTextStyles.subTitle
            .copyWith(color: MyColors.blackColor, fontWeight: FontWeight.bold),
        onChanged: (value) {
          if (widget.action != null) {
            widget.action!(value);
            CEC.errorMessage.value = "";
          }
        },
        onTap: () {
          if (widget.onTap != null) {
            widget.onTap!();
          }
        },
        decoration: InputDecoration(
            border: InputBorder.none,
            hintText: widget.textHint,
            hintStyle:
                MyTextStyles.body.copyWith(fontWeight: FontWeight.normal),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10)),
      ),
    );
  }
}

class DetailTextFieldWidget extends StatefulWidget {
  final String textHint;
  final Function(String)? action;
  final String? placeHolder;
  final VoidCallback? onTap;
  final TextEditingController controller;

  const DetailTextFieldWidget(
      {required this.textHint,
      this.action,
      this.placeHolder = "",
      super.key,
      this.onTap,
      required this.controller});

  @override
  State<DetailTextFieldWidget> createState() => _DetailTextFieldWidgetState();
}

class _DetailTextFieldWidgetState extends State<DetailTextFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: textFieldSize,
      alignment: Alignment.center,
      //padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: MyColors.containerSecondColor,
      ),
      child: TextFormField(
        controller: widget.controller,
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
        style: MyTextStyles.subTitle.copyWith(
          color: MyColors.blackColor,
          fontWeight: FontWeight.bold,
        ),
        onChanged: (value) {
          if (widget.action != null) {
            widget.action!(value);
            CEC.errorMessage.value = "";
          }
        },
        onTap: () {
          if (widget.onTap != null) {
            widget.onTap!();
          }
        },
        decoration: InputDecoration(
            border: InputBorder.none,
            hintText: widget.textHint,
            hintStyle:
                MyTextStyles.body.copyWith(fontWeight: FontWeight.normal),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10)),
      ),
    );
  }
}

class CustomCurencyFieldWidget extends StatefulWidget {
  final String textHint;
  final Function(String)? action;

  final VoidCallback? onTap;
  final TextEditingController controller;

  const CustomCurencyFieldWidget({
    required this.textHint,
    required this.controller,
    this.action,
    this.onTap,
    super.key,
  });

  @override
  State<CustomCurencyFieldWidget> createState() =>
      _CustomCurencyFieldWidgetState();
}

class _CustomCurencyFieldWidgetState extends State<CustomCurencyFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: textFieldSize,
      alignment: Alignment.center,
      //padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: MyColors.containerSecondColor,
      ),
      child: TextFormField(
        controller: widget.controller,
        inputFormatters: [
          NumericTextFormatter(),
          LengthLimitingTextInputFormatter(20),
        ],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.right,
        textDirection: TextDirection.ltr,
        style: MyTextStyles.subTitle
            .copyWith(color: MyColors.blackColor, fontWeight: FontWeight.bold),
        onChanged: (value) {
          if (widget.action != null) {
            widget.action!(value);
            CEC.errorMessage.value = "";
          }
        },
        onTap: () {
          if (widget.onTap != null) {
            widget.onTap!();
          }
        },
        decoration: InputDecoration(
            border: InputBorder.none,
            hintText: widget.textHint,
            hintStyle:
                MyTextStyles.body.copyWith(fontWeight: FontWeight.normal),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10)),
      ),
    );
  }
}

/// Formats money input as "1,234.56": digits, thousands separators and at
/// most [GlobalUtitlity.moneyDecimalDigits] decimal places.
class NumericTextFormatter extends TextInputFormatter {
  static const _easternDigits = '٠١٢٣٤٥٦٧٨٩';
  static const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text == oldValue.text) return newValue;

    final initialCursor = newValue.selection.isValid
        ? newValue.selection.end.clamp(0, newValue.text.length)
        : newValue.text.length;

    var text = newValue.text;
    var cursor = initialCursor;
    // Keyboards with a decimal comma send ',' for the decimal key.
    final typedOneChar = text.length == oldValue.text.length + 1 && cursor > 0;
    if (typedOneChar && text[cursor - 1] == ',' && !_hasDecimalPoint(text)) {
      text = text.replaceRange(cursor - 1, cursor, '.');
    }
    // Backspace over a thousands separator removes the digit before it.
    final deletedOneChar = text.length == oldValue.text.length - 1 &&
        cursor > 0 &&
        cursor < oldValue.text.length &&
        oldValue.text[cursor] == ',';
    if (deletedOneChar) {
      text = text.replaceRange(cursor - 1, cursor, '');
      cursor--;
    }

    final clean = _normalize(text);
    final significantAfterCursor = _normalize(text.substring(cursor)).length;

    final dot = clean.indexOf('.');
    if (dot != -1 && clean.indexOf('.', dot + 1) != -1) return oldValue;

    var intPart = dot == -1 ? clean : clean.substring(0, dot);
    var decPart = dot == -1 ? '' : clean.substring(dot + 1);
    if (decPart.length > GlobalUtitlity.moneyDecimalDigits) {
      decPart = decPart.substring(0, GlobalUtitlity.moneyDecimalDigits);
    }
    intPart = intPart.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (intPart.isEmpty) {
      if (dot == -1) return const TextEditingValue();
      intPart = '0';
    }

    final grouped = intPart.replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',');
    final formatted = dot == -1 ? grouped : '$grouped.$decPart';

    var offset = formatted.length;
    var remaining = significantAfterCursor;
    while (offset > 0 && remaining > 0) {
      offset--;
      if (formatted[offset] != ',') remaining--;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  static bool _hasDecimalPoint(String text) =>
      text.contains('.') || text.contains('٫');

  static String _normalize(String text) {
    final buffer = StringBuffer();
    for (final char in text.split('')) {
      final eastern = _easternDigits.indexOf(char);
      final persian = _persianDigits.indexOf(char);
      if (eastern != -1) {
        buffer.write(eastern);
      } else if (persian != -1) {
        buffer.write(persian);
      } else if (char == '٫') {
        buffer.write('.');
      } else if (RegExp(r'[0-9.]').hasMatch(char)) {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
