import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
enum BannerType {
  promotional,
  loyalty,
  informational,
  policyRenewal,
}
enum BannerActionType {
  route,
  url,
  none,
}
enum BannerPosition {
  belowQuickActions,
  aboveHero,
  betweenSections,
}
class BannerButton {
  final String label;
  final BannerActionType actionType;
  final String? actionValue;
  final String? buttonColor;
  BannerButton({
    required this.label,
    required this.actionType,
    this.actionValue,
    this.buttonColor,
  });
  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'actionType': actionType.toString().split('.').last,
      'actionValue': actionValue,
      'buttonColor': buttonColor,
    };
  }
  factory BannerButton.fromMap(Map<String, dynamic> map) {
    BannerActionType actionType = BannerActionType.none;
    final actionTypeString = map['actionType'] as String?;
    if (actionTypeString != null) {
      actionType = BannerActionType.values.firstWhere(
        (e) => e.toString().split('.').last == actionTypeString,
        orElse: () => BannerActionType.none,
      );
    }
    return BannerButton(
      label: map['label'] ?? '',
      actionType: actionType,
      actionValue: map['actionValue'],
      buttonColor: map['buttonColor'],
    );
  }
  BannerButton copyWith({
    String? label,
    BannerActionType? actionType,
    String? actionValue,
    String? buttonColor,
  }) {
    return BannerButton(
      label: label ?? this.label,
      actionType: actionType ?? this.actionType,
      actionValue: actionValue ?? this.actionValue,
      buttonColor: buttonColor ?? this.buttonColor,
    );
  }
}
class BannerModel {
  final String id;
  final String title;
  final String? subtitle;
  final String? description;
  final String? titleAr;
  final String? subtitleAr;
  final String? descriptionAr;
  final BannerType bannerType;
  final String? imageUrl;
  final String? imagePath;
  final String? backgroundColor;
  final String? textColor;
  final double overlayOpacity;
  final BannerButton? primaryButton;
  final BannerButton? secondaryButton;
  final BannerPosition position;
  final int order;
  final bool isActive;
  final double? aspectRatio;
  final double? imageWidth;
  final double? imageHeight;
  final int? fileSizeBytes;
  final String? imageFormat;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String updatedBy;
  BannerModel({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    this.titleAr,
    this.subtitleAr,
    this.descriptionAr,
    this.bannerType = BannerType.promotional,
    this.imageUrl,
    this.imagePath,
    this.backgroundColor,
    this.textColor,
    this.overlayOpacity = 0.0,
    this.primaryButton,
    this.secondaryButton,
    this.position = BannerPosition.belowQuickActions,
    this.order = 0,
    this.isActive = true,
    this.aspectRatio,
    this.imageWidth,
    this.imageHeight,
    this.fileSizeBytes,
    this.imageFormat,
    required this.createdAt,
    required this.lastUpdated,
    required this.updatedBy,
  });
  factory BannerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BannerModel.fromMap(data, doc.id);
  }
  factory BannerModel.fromMap(Map<String, dynamic> map, String id) {
    BannerType bannerType = BannerType.promotional;
    final typeString = map['bannerType'] as String?;
    if (typeString != null) {
      bannerType = BannerType.values.firstWhere(
        (e) => e.toString().split('.').last == typeString,
        orElse: () => BannerType.promotional,
      );
    }
    BannerPosition position = BannerPosition.belowQuickActions;
    final positionString = map['position'] as String?;
    if (positionString != null) {
      position = BannerPosition.values.firstWhere(
        (e) => e.toString().split('.').last == positionString,
        orElse: () => BannerPosition.belowQuickActions,
      );
    }
    BannerButton? primaryButton;
    if (map['primaryButton'] != null) {
      primaryButton = BannerButton.fromMap(
        map['primaryButton'] as Map<String, dynamic>,
      );
    }
    BannerButton? secondaryButton;
    if (map['secondaryButton'] != null) {
      secondaryButton = BannerButton.fromMap(
        map['secondaryButton'] as Map<String, dynamic>,
      );
    }
    return BannerModel(
      id: id,
      title: map['title'] ?? '',
      subtitle: map['subtitle'],
      description: map['description'],
      titleAr: map['titleAr'] ?? map['title_ar'],
      subtitleAr: map['subtitleAr'] ?? map['subtitle_ar'],
      descriptionAr: map['descriptionAr'] ?? map['description_ar'],
      bannerType: bannerType,
      imageUrl: map['imageUrl'],
      imagePath: map['imagePath'],
      backgroundColor: map['backgroundColor'],
      textColor: map['textColor'],
      overlayOpacity: (map['overlayOpacity'] as num?)?.toDouble() ?? 0.0,
      primaryButton: primaryButton,
      secondaryButton: secondaryButton,
      position: position,
      order: map['order'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      aspectRatio: map['aspectRatio']?.toDouble(),
      imageWidth: map['imageWidth']?.toDouble(),
      imageHeight: map['imageHeight']?.toDouble(),
      fileSizeBytes: map['fileSizeBytes'] as int?,
      imageFormat: map['imageFormat'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      lastUpdated: map['lastUpdated'] != null
          ? (map['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
      updatedBy: map['updatedBy'] ?? 'admin',
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'description': description,
      if (titleAr != null) 'titleAr': titleAr,
      if (subtitleAr != null) 'subtitleAr': subtitleAr,
      if (descriptionAr != null) 'descriptionAr': descriptionAr,
      'bannerType': bannerType.toString().split('.').last,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'backgroundColor': backgroundColor,
      'textColor': textColor,
      'overlayOpacity': overlayOpacity,
      'primaryButton': primaryButton?.toMap(),
      'secondaryButton': secondaryButton?.toMap(),
      'position': position.toString().split('.').last,
      'order': order,
      'isActive': isActive,
      'aspectRatio': aspectRatio,
      'imageWidth': imageWidth,
      'imageHeight': imageHeight,
      'fileSizeBytes': fileSizeBytes,
      'imageFormat': imageFormat,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
    };
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'description': description,
      if (titleAr != null) 'titleAr': titleAr,
      if (subtitleAr != null) 'subtitleAr': subtitleAr,
      if (descriptionAr != null) 'descriptionAr': descriptionAr,
      'bannerType': bannerType.toString().split('.').last,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'backgroundColor': backgroundColor,
      'textColor': textColor,
      'overlayOpacity': overlayOpacity,
      'primaryButton': primaryButton?.toMap(),
      'secondaryButton': secondaryButton?.toMap(),
      'position': position.toString().split('.').last,
      'order': order,
      'isActive': isActive,
      'aspectRatio': aspectRatio,
      'imageWidth': imageWidth,
      'imageHeight': imageHeight,
      'fileSizeBytes': fileSizeBytes,
      'imageFormat': imageFormat,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
    };
  }
  BannerModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? titleAr,
    String? subtitleAr,
    String? descriptionAr,
    BannerType? bannerType,
    String? imageUrl,
    String? imagePath,
    String? backgroundColor,
    String? textColor,
    double? overlayOpacity,
    BannerButton? primaryButton,
    BannerButton? secondaryButton,
    BannerPosition? position,
    int? order,
    bool? isActive,
    double? aspectRatio,
    double? imageWidth,
    double? imageHeight,
    int? fileSizeBytes,
    String? imageFormat,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return BannerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      titleAr: titleAr ?? this.titleAr,
      subtitleAr: subtitleAr ?? this.subtitleAr,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      bannerType: bannerType ?? this.bannerType,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      primaryButton: primaryButton ?? this.primaryButton,
      secondaryButton: secondaryButton ?? this.secondaryButton,
      position: position ?? this.position,
      order: order ?? this.order,
      isActive: isActive ?? this.isActive,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      imageWidth: imageWidth ?? this.imageWidth,
      imageHeight: imageHeight ?? this.imageHeight,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      imageFormat: imageFormat ?? this.imageFormat,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
  factory BannerModel.defaultBanner() {
    final now = DateTime.now();
    return BannerModel(
      id: '',
      title: 'New Banner'.tr(),
      bannerType: BannerType.promotional,
      position: BannerPosition.belowQuickActions,
      order: 0,
      isActive: true,
      createdAt: now,
      lastUpdated: now,
      updatedBy: 'system',
    );
  }
  static double? calculateAspectRatio(double? width, double? height) {
    if (width != null && height != null && height > 0) {
      return width / height;
    }
    return null;
  }
  @override
  String toString() {
    return 'BannerModel(id: $id, title: $title, type: $bannerType, active: $isActive)';
  }
}