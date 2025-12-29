import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
class ArticleModel {
  final String id;
  final String title;
  final String? titleAr;
  final String? content;
  final String? contentAr;
  final String? imageUrl;
  final String? imagePath;
  final String? externalUrl;
  final int order;
  final bool isActive;
  final double? imageWidth;
  final double? imageHeight;
  final int? fileSizeBytes;
  final String? imageFormat;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String updatedBy;
  ArticleModel({
    required this.id,
    required this.title,
    this.titleAr,
    this.content,
    this.contentAr,
    this.imageUrl,
    this.imagePath,
    this.externalUrl,
    this.order = 0,
    this.isActive = true,
    this.imageWidth,
    this.imageHeight,
    this.fileSizeBytes,
    this.imageFormat,
    required this.createdAt,
    required this.lastUpdated,
    required this.updatedBy,
  });
  factory ArticleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ArticleModel.fromMap(data, doc.id);
  }
  factory ArticleModel.fromMap(Map<String, dynamic> map, String id) {
    return ArticleModel(
      id: id,
      title: map['title'] ?? '',
      titleAr: map['titleAr'] ?? map['title_ar'],
      content: map['content'],
      contentAr: map['contentAr'] ?? map['content_ar'],
      imageUrl: map['imageUrl'],
      imagePath: map['imagePath'],
      externalUrl: map['externalUrl'],
      order: map['order'] as int? ?? 0,
      isActive: map['isActive'] as bool? ?? true,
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
      if (titleAr != null) 'titleAr': titleAr,
      if (content != null) 'content': content,
      if (contentAr != null) 'contentAr': contentAr,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      if (externalUrl != null) 'externalUrl': externalUrl,
      'order': order,
      'isActive': isActive,
      if (imageWidth != null) 'imageWidth': imageWidth,
      if (imageHeight != null) 'imageHeight': imageHeight,
      if (fileSizeBytes != null) 'fileSizeBytes': fileSizeBytes,
      if (imageFormat != null) 'imageFormat': imageFormat,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
    };
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'title': title,
      if (titleAr != null) 'titleAr': titleAr,
      if (content != null) 'content': content,
      if (contentAr != null) 'contentAr': contentAr,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      if (externalUrl != null) 'externalUrl': externalUrl,
      'order': order,
      'isActive': isActive,
      if (imageWidth != null) 'imageWidth': imageWidth,
      if (imageHeight != null) 'imageHeight': imageHeight,
      if (fileSizeBytes != null) 'fileSizeBytes': fileSizeBytes,
      if (imageFormat != null) 'imageFormat': imageFormat,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
    };
  }
  ArticleModel copyWith({
    String? id,
    String? title,
    String? titleAr,
    String? content,
    String? contentAr,
    String? imageUrl,
    String? imagePath,
    String? externalUrl,
    int? order,
    bool? isActive,
    double? imageWidth,
    double? imageHeight,
    int? fileSizeBytes,
    String? imageFormat,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return ArticleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      content: content ?? this.content,
      contentAr: contentAr ?? this.contentAr,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      externalUrl: externalUrl ?? this.externalUrl,
      order: order ?? this.order,
      isActive: isActive ?? this.isActive,
      imageWidth: imageWidth ?? this.imageWidth,
      imageHeight: imageHeight ?? this.imageHeight,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      imageFormat: imageFormat ?? this.imageFormat,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
  factory ArticleModel.defaultArticle() {
    final now = DateTime.now();
    return ArticleModel(
      id: '',
      title: 'New Article'.tr(),
      order: 0,
      isActive: true,
      createdAt: now,
      lastUpdated: now,
      updatedBy: 'system',
    );
  }
  @override
  String toString() {
    return 'ArticleModel(id: $id, title: $title, active: $isActive)';
  }
}