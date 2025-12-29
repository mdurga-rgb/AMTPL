import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
class LanguageDataHelper {
  static String getDisplayText({
    required BuildContext context,
    String? descAr,
    String? descEn,
    String? nameAr,
    String? nameEn,
    String? titleAr,
    String? titleEn,
    String? fallback,
  }) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.isArabic;
    if (isArabic) {
      if (descAr != null && descAr.isNotEmpty) return descAr;
      if (nameAr != null && nameAr.isNotEmpty) return nameAr;
      if (titleAr != null && titleAr.isNotEmpty) return titleAr;
      if (descEn != null && descEn.isNotEmpty) return descEn;
      if (nameEn != null && nameEn.isNotEmpty) return nameEn;
      if (titleEn != null && titleEn.isNotEmpty) return titleEn;
    } else {
      if (descEn != null && descEn.isNotEmpty) return descEn;
      if (nameEn != null && nameEn.isNotEmpty) return nameEn;
      if (titleEn != null && titleEn.isNotEmpty) return titleEn;
      if (descAr != null && descAr.isNotEmpty) return descAr;
      if (nameAr != null && nameAr.isNotEmpty) return nameAr;
      if (titleAr != null && titleAr.isNotEmpty) return titleAr;
    }
    return fallback ?? '';
  }
  static String getDisplayTextFromMap({
    required BuildContext context,
    required Map<String, dynamic> data,
    String? fallback,
  }) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.isArabic;
    if (isArabic) {
      if (data['descAr'] != null && data['descAr'].toString().isNotEmpty) {
        return data['descAr'].toString();
      }
      if (data['nameAr'] != null && data['nameAr'].toString().isNotEmpty) {
        return data['nameAr'].toString();
      }
      if (data['titleAr'] != null && data['titleAr'].toString().isNotEmpty) {
        return data['titleAr'].toString();
      }
      if (data['DescAr'] != null && data['DescAr'].toString().isNotEmpty) {
        return data['DescAr'].toString();
      }
      if (data['NameAr'] != null && data['NameAr'].toString().isNotEmpty) {
        return data['NameAr'].toString();
      }
      if (data['TitleAr'] != null && data['TitleAr'].toString().isNotEmpty) {
        return data['TitleAr'].toString();
      }
      if (data['StatusDescAr'] != null &&
          data['StatusDescAr'].toString().isNotEmpty) {
        return data['StatusDescAr'].toString();
      }
      if (data['CoverDescriptionAr'] != null &&
          data['CoverDescriptionAr'].toString().isNotEmpty) {
        return data['CoverDescriptionAr'].toString();
      }
      if (data['descEn'] != null && data['descEn'].toString().isNotEmpty) {
        return data['descEn'].toString();
      }
      if (data['nameEn'] != null && data['nameEn'].toString().isNotEmpty) {
        return data['nameEn'].toString();
      }
      if (data['titleEn'] != null && data['titleEn'].toString().isNotEmpty) {
        return data['titleEn'].toString();
      }
      if (data['DescEn'] != null && data['DescEn'].toString().isNotEmpty) {
        return data['DescEn'].toString();
      }
      if (data['NameEn'] != null && data['NameEn'].toString().isNotEmpty) {
        return data['NameEn'].toString();
      }
      if (data['TitleEn'] != null && data['TitleEn'].toString().isNotEmpty) {
        return data['TitleEn'].toString();
      }
      if (data['StatusDesc'] != null &&
          data['StatusDesc'].toString().isNotEmpty) {
        return data['StatusDesc'].toString();
      }
      if (data['CoverDescriptionEn'] != null &&
          data['CoverDescriptionEn'].toString().isNotEmpty) {
        return data['CoverDescriptionEn'].toString();
      }
      if (data['CoverDescription'] != null &&
          data['CoverDescription'].toString().isNotEmpty) {
        return data['CoverDescription'].toString();
      }
    } else {
      if (data['descEn'] != null && data['descEn'].toString().isNotEmpty) {
        return data['descEn'].toString();
      }
      if (data['nameEn'] != null && data['nameEn'].toString().isNotEmpty) {
        return data['nameEn'].toString();
      }
      if (data['titleEn'] != null && data['titleEn'].toString().isNotEmpty) {
        return data['titleEn'].toString();
      }
      if (data['DescEn'] != null && data['DescEn'].toString().isNotEmpty) {
        return data['DescEn'].toString();
      }
      if (data['NameEn'] != null && data['NameEn'].toString().isNotEmpty) {
        return data['NameEn'].toString();
      }
      if (data['TitleEn'] != null && data['TitleEn'].toString().isNotEmpty) {
        return data['TitleEn'].toString();
      }
      if (data['StatusDesc'] != null &&
          data['StatusDesc'].toString().isNotEmpty) {
        return data['StatusDesc'].toString();
      }
      if (data['CoverDescriptionEn'] != null &&
          data['CoverDescriptionEn'].toString().isNotEmpty) {
        return data['CoverDescriptionEn'].toString();
      }
      if (data['CoverDescription'] != null &&
          data['CoverDescription'].toString().isNotEmpty) {
        return data['CoverDescription'].toString();
      }
      if (data['descAr'] != null && data['descAr'].toString().isNotEmpty) {
        return data['descAr'].toString();
      }
      if (data['nameAr'] != null && data['nameAr'].toString().isNotEmpty) {
        return data['nameAr'].toString();
      }
      if (data['titleAr'] != null && data['titleAr'].toString().isNotEmpty) {
        return data['titleAr'].toString();
      }
      if (data['DescAr'] != null && data['DescAr'].toString().isNotEmpty) {
        return data['DescAr'].toString();
      }
      if (data['NameAr'] != null && data['NameAr'].toString().isNotEmpty) {
        return data['NameAr'].toString();
      }
      if (data['TitleAr'] != null && data['TitleAr'].toString().isNotEmpty) {
        return data['TitleAr'].toString();
      }
      if (data['StatusDescAr'] != null &&
          data['StatusDescAr'].toString().isNotEmpty) {
        return data['StatusDescAr'].toString();
      }
      if (data['CoverDescriptionAr'] != null &&
          data['CoverDescriptionAr'].toString().isNotEmpty) {
        return data['CoverDescriptionAr'].toString();
      }
    }
    if (data['desc'] != null && data['desc'].toString().isNotEmpty) {
      return data['desc'].toString();
    }
    if (data['name'] != null && data['name'].toString().isNotEmpty) {
      return data['name'].toString();
    }
    if (data['title'] != null && data['title'].toString().isNotEmpty) {
      return data['title'].toString();
    }
    return fallback ?? '';
  }
  static String getDocumentName({
    required BuildContext context,
    String? documentNameEN,
    String? documentNameBL,
    String? fallback,
  }) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.isArabic;
    if (isArabic) {
      return documentNameBL ?? documentNameEN ?? fallback ?? '';
    } else {
      return documentNameEN ?? documentNameBL ?? fallback ?? '';
    }
  }
}