import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
class CurrencySymbolWidget extends StatelessWidget {
  final double? height;
  final double? width;
  final Color? color;
  final Alignment alignment;
  const CurrencySymbolWidget({
    super.key,
    this.height = 16.0,
    this.width,
    this.color,
    this.alignment = Alignment.center,
  });
  @override
  Widget build(BuildContext context) {
    final int? cacheWidth = width != null ? (width! * 2).round() : null;
    final int? cacheHeight = height != null ? (height! * 2).round() : null;
    Widget imageWidget = Image.asset(
      'assets/currency_symbol.png',
      height: height,
      width: width,
      fit: BoxFit.contain,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      errorBuilder: (context, error, stackTrace) {
        return Text(
          'SAR'.tr(),
          style: TextStyle(
            fontSize: height ?? 16.0,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
    if (color != null) {
      imageWidget = ColorFiltered(
        colorFilter: ColorFilter.mode(color!, BlendMode.srcIn),
        child: imageWidget,
      );
    }
    return Align(alignment: alignment, child: imageWidget);
  }
}