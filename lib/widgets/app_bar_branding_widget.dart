import 'package:flutter/material.dart';
import '../models/app_branding_model.dart';
import '../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class AppBarBrandingWidget extends StatelessWidget {
  final AppBrandingModel? branding;
  final bool isLoading;
  const AppBarBrandingWidget({
    super.key,
    required this.branding,
    this.isLoading = false,
  });
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    final displayMode =
        branding?.displayMode ?? AppBrandingDisplayMode.textOnly;
    final appTitle = branding?.appTitle ?? 'AMTPL';
    final logoUrl = branding?.logoUrl;
    switch (displayMode) {
      case AppBrandingDisplayMode.textOnly:
        return _buildTextOnly(appTitle);
      case AppBrandingDisplayMode.imageOnly:
        return _buildImageOnly(logoUrl);
      case AppBrandingDisplayMode.imageAndText:
        return _buildImageAndText(logoUrl, appTitle);
    }
  }
  Widget _buildTextOnly(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    );
  }
  Widget _buildImageOnly(String? logoUrl) {
    if (logoUrl == null || logoUrl.isEmpty) {
      return Text('AMTPL'.tr());
    }
    return SizedBox(
      height: 40,
      child: LightweightImageWidget(
        imagePath: logoUrl,
        fit: BoxFit.contain,
        errorWidget: Text('AMTPL'.tr()),
      ),
    );
  }
  Widget _buildImageAndText(String? logoUrl, String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (logoUrl != null && logoUrl.isNotEmpty) ...[
          SizedBox(
            height: 32,
            child: LightweightImageWidget(
              imagePath: logoUrl,
              fit: BoxFit.contain,
              errorWidget: const SizedBox.shrink(),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}