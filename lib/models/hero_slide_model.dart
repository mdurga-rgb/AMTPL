import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
class HeroSlideModel {
  final String id;
  final String? imageUrl;
  final String? imagePath;
  final String title;
  final String subtitle;
  final String? titleAr;
  final String? subtitleAr;
  final bool isActive;
  final int displayDuration;
  final int order;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String updatedBy;
  final double? imageWidth;
  final double? imageHeight;
  final double? aspectRatio;
  final int? fileSizeBytes;
  final String? imageFormat;
  const HeroSlideModel({
    required this.id,
    this.imageUrl,
    this.imagePath,
    required this.title,
    required this.subtitle,
    this.titleAr,
    this.subtitleAr,
    this.isActive = true,
    this.displayDuration = 5,
    this.order = 0,
    required this.createdAt,
    required this.lastUpdated,
    required this.updatedBy,
    this.imageWidth,
    this.imageHeight,
    this.aspectRatio,
    this.fileSizeBytes,
    this.imageFormat,
  });
  factory HeroSlideModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HeroSlideModel.fromMap(data, doc.id);
  }
  factory HeroSlideModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return HeroSlideModel(
      id: docId ?? map['id'] ?? '',
      imageUrl: map['imageUrl'],
      imagePath: map['imagePath'],
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      titleAr: map['titleAr'] ?? map['title_ar'],
      subtitleAr: map['subtitleAr'] ?? map['subtitle_ar'],
      isActive: map['isActive'] ?? true,
      displayDuration: map['displayDuration'] ?? 5,
      order: map['order'] ?? 0,
      createdAt:
          map['createdAt'] != null
              ? (map['createdAt'] as Timestamp).toDate()
              : DateTime.now(),
      lastUpdated:
          map['lastUpdated'] != null
              ? (map['lastUpdated'] as Timestamp).toDate()
              : DateTime.now(),
      updatedBy: map['updatedBy'] ?? 'admin',
      imageWidth: map['imageWidth']?.toDouble(),
      imageHeight: map['imageHeight']?.toDouble(),
      aspectRatio: map['aspectRatio']?.toDouble(),
      fileSizeBytes: map['fileSizeBytes'] as int?,
      imageFormat: map['imageFormat'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'title': title,
      'subtitle': subtitle,
      if (titleAr != null) 'titleAr': titleAr,
      if (subtitleAr != null) 'subtitleAr': subtitleAr,
      'isActive': isActive,
      'displayDuration': displayDuration,
      'order': order,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
      if (imageWidth != null) 'imageWidth': imageWidth,
      if (imageHeight != null) 'imageHeight': imageHeight,
      if (aspectRatio != null) 'aspectRatio': aspectRatio,
      if (fileSizeBytes != null) 'fileSizeBytes': fileSizeBytes,
      if (imageFormat != null) 'imageFormat': imageFormat,
    };
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'title': title,
      'subtitle': subtitle,
      if (titleAr != null) 'titleAr': titleAr,
      if (subtitleAr != null) 'subtitleAr': subtitleAr,
      'isActive': isActive,
      'displayDuration': displayDuration,
      'order': order,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
      if (imageWidth != null) 'imageWidth': imageWidth,
      if (imageHeight != null) 'imageHeight': imageHeight,
      if (aspectRatio != null) 'aspectRatio': aspectRatio,
      if (fileSizeBytes != null) 'fileSizeBytes': fileSizeBytes,
      if (imageFormat != null) 'imageFormat': imageFormat,
    };
  }
  HeroSlideModel copyWith({
    String? id,
    String? imageUrl,
    String? imagePath,
    String? title,
    String? subtitle,
    String? titleAr,
    String? subtitleAr,
    bool? isActive,
    int? displayDuration,
    int? order,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
    double? imageWidth,
    double? imageHeight,
    double? aspectRatio,
    int? fileSizeBytes,
    String? imageFormat,
  }) {
    return HeroSlideModel(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      titleAr: titleAr ?? this.titleAr,
      subtitleAr: subtitleAr ?? this.subtitleAr,
      isActive: isActive ?? this.isActive,
      displayDuration: displayDuration ?? this.displayDuration,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
      imageWidth: imageWidth ?? this.imageWidth,
      imageHeight: imageHeight ?? this.imageHeight,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      imageFormat: imageFormat ?? this.imageFormat,
    );
  }
  static double? calculateAspectRatio(double? width, double? height) {
    if (width != null && height != null && height > 0) {
      return width / height;
    }
    return null;
  }
  static const double recommendedAspectRatio = 16 / 9;
  bool get hasRecommendedRatio {
    if (aspectRatio == null) return false;
    final diff = (aspectRatio! - recommendedAspectRatio).abs();
    return diff < 0.1;
  }
  factory HeroSlideModel.defaultSlide() {
    final now = DateTime.now();
    return HeroSlideModel(
      id: '',
      title: 'Welcome to Insurance'.tr(),
      subtitle: 'Your trusted insurance partner'.tr(),
      isActive: true,
      displayDuration: 5,
      order: 0,
      createdAt: now,
      lastUpdated: now,
      updatedBy: 'system',
    );
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HeroSlideModel &&
        other.id == id &&
        other.imageUrl == imageUrl &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.isActive == isActive &&
        other.displayDuration == displayDuration &&
        other.order == order &&
        other.createdAt == createdAt &&
        other.lastUpdated == lastUpdated &&
        other.updatedBy == updatedBy;
  }
  @override
  int get hashCode {
    return id.hashCode ^
        imageUrl.hashCode ^
        title.hashCode ^
        subtitle.hashCode ^
        isActive.hashCode ^
        displayDuration.hashCode ^
        order.hashCode ^
        createdAt.hashCode ^
        lastUpdated.hashCode ^
        updatedBy.hashCode;
  }
  @override
  String toString() {
    return 'HeroSlideModel(id: $id, title: $title, isActive: $isActive, order: $order)';
  }
}