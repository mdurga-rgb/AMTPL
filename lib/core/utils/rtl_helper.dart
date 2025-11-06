import 'package:flutter/material.dart';
import '../../config/app_constants.dart';

class RtlHelper {
  // Check if current locale is Arabic
  static bool isArabic(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == AppConstants.arabicCode;
  }

  // Get text direction based on locale
  static TextDirection getTextDirection(BuildContext context) {
    return isArabic(context) ? TextDirection.rtl : TextDirection.ltr;
  }

  // Get alignment for RTL support
  static Alignment getAlignment(
    BuildContext context, {
    Alignment? defaultAlignment,
  }) {
    if (isArabic(context)) {
      return defaultAlignment ?? Alignment.centerRight;
    }
    return defaultAlignment ?? Alignment.centerLeft;
  }

  // Get cross axis alignment for RTL support
  static CrossAxisAlignment getCrossAxisAlignment(BuildContext context) {
    return isArabic(context)
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
  }

  // Get main axis alignment for RTL support
  static MainAxisAlignment getMainAxisAlignment(BuildContext context) {
    return isArabic(context) ? MainAxisAlignment.end : MainAxisAlignment.start;
  }

  // Get edge insets for RTL support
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

  // Get border radius for RTL support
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

  // Wrap widget with RTL direction
  static Widget wrapWithRtl(BuildContext context, Widget child) {
    return Directionality(
      textDirection: getTextDirection(context),
      child: child,
    );
  }

  // Get icon based on RTL
  static IconData getRtlIcon(
    BuildContext context,
    IconData ltrIcon,
    IconData rtlIcon,
  ) {
    return isArabic(context) ? rtlIcon : ltrIcon;
  }

  // Get text alignment for RTL support
  static TextAlign getTextAlign(BuildContext context) {
    return isArabic(context) ? TextAlign.right : TextAlign.left;
  }
}
