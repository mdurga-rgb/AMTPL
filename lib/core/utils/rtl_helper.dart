import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
class RtlHelper {
  static bool isArabic(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == AppConstants.arabicCode;
  }
  static TextDirection getTextDirection(BuildContext context) {
    return isArabic(context) ? TextDirection.rtl : TextDirection.ltr;
  }
  static Alignment getAlignment(
    BuildContext context, {
    Alignment? defaultAlignment,
  }) {
    if (isArabic(context)) {
      return defaultAlignment ?? Alignment.centerRight;
    }
    return defaultAlignment ?? Alignment.centerLeft;
  }
  static CrossAxisAlignment getCrossAxisAlignment(BuildContext context) {
    return isArabic(context)
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
  }
  static MainAxisAlignment getMainAxisAlignment(BuildContext context) {
    return isArabic(context) ? MainAxisAlignment.end : MainAxisAlignment.start;
  }
  static EdgeInsets getEdgeInsets(
    BuildContext context, {
    double left = 0,
    double right = 0,
    double top = 0,
    double bottom = 0,
  }) {
    if (isArabic(context)) {
      return EdgeInsets.only(
        left: right,
        right: left,
        top: top,
        bottom: bottom,
      );
    }
    return EdgeInsets.only(left: left, right: right, top: top, bottom: bottom);
  }
  static BorderRadius getBorderRadius(
    BuildContext context, {
    double topLeft = 0,
    double topRight = 0,
    double bottomLeft = 0,
    double bottomRight = 0,
  }) {
    if (isArabic(context)) {
      return BorderRadius.only(
        topLeft: Radius.circular(topRight),
        topRight: Radius.circular(topLeft),
        bottomLeft: Radius.circular(bottomRight),
        bottomRight: Radius.circular(bottomLeft),
      );
    }
    return BorderRadius.only(
      topLeft: Radius.circular(topLeft),
      topRight: Radius.circular(topRight),
      bottomLeft: Radius.circular(bottomLeft),
      bottomRight: Radius.circular(bottomRight),
    );
  }
  static Widget wrapWithRtl(BuildContext context, Widget child) {
    return Directionality(
      textDirection: getTextDirection(context),
      child: child,
    );
  }
  static IconData getRtlIcon(
    BuildContext context,
    IconData ltrIcon,
    IconData rtlIcon,
  ) {
    return isArabic(context) ? rtlIcon : ltrIcon;
  }
  static TextAlign getTextAlign(BuildContext context) {
    return isArabic(context) ? TextAlign.right : TextAlign.left;
  }
}