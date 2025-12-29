import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../widgets/currency_symbol_widget.dart';
import 'rtl_helper.dart';
class CurrencyFormatter {
  static final _formatter = NumberFormat('#,##0.00');
  static Widget formatCurrencyWithImage(
    double amount, {
    double? imageSize,
    TextStyle? textStyle,
    double spacing = 4.0,
    required BuildContext context,
  }) {
    final formattedAmount = _formatter.format(amount);
    final textDirection = RtlHelper.getTextDirection(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: textDirection,
      children: [
        CurrencySymbolWidget(
          height: imageSize ?? 16.0,
          color: textStyle?.color,
        ),
        SizedBox(width: spacing),
        Text(
          formattedAmount,
          style: textStyle,
        ),
      ],
    );
  }
  static String formatCurrencyText(
    double amount, {
    bool includeSymbol = true,
  }) {
    final formattedAmount = _formatter.format(amount);
    return includeSymbol ? 'SAR $formattedAmount' : formattedAmount;
  }
  static String formatCurrencySimple(double amount) {
    return _formatter.format(amount);
  }
  static Widget formatCurrencyTextWidget(
    double amount, {
    double? imageSize,
    TextStyle? textStyle,
    double spacing = 4.0,
    required BuildContext context,
  }) {
    return formatCurrencyWithImage(
      amount,
      imageSize: imageSize,
      textStyle: textStyle,
      spacing: spacing,
      context: context,
    );
  }
}