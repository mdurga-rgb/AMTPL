import 'package:cloud_firestore/cloud_firestore.dart';
enum AppBrandingDisplayMode {
  textOnly,
  imageOnly,
  imageAndText,
}
class AppBrandingModel {
  final String appTitle;
  final String? logoUrl;
  final String? logoPath;
  final AppBrandingDisplayMode displayMode;
  final double? logoWidth;
  final double? logoHeight;
  final double? aspectRatio;
  final int? fileSizeBytes;
  final String? imageFormat;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String updatedBy;
  const AppBrandingModel({
    required this.appTitle,
    this.logoUrl,
    this.logoPath,
    this.displayMode = AppBrandingDisplayMode.textOnly,
    this.logoWidth,
    this.logoHeight,
    this.aspectRatio,
    this.fileSizeBytes,
    this.imageFormat,
    required this.createdAt,
    required this.lastUpdated,
    required this.updatedBy,
  });
  factory AppBrandingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppBrandingModel.fromMap(data);
  }
  factory AppBrandingModel.fromMap(Map<String, dynamic> map) {
    AppBrandingDisplayMode displayMode = AppBrandingDisplayMode.textOnly;
    final modeString = map['displayMode'] as String?;
    if (modeString != null) {
      displayMode = AppBrandingDisplayMode.values.firstWhere(
        (e) => e.toString().split('.').last == modeString,
        orElse: () => AppBrandingDisplayMode.textOnly,
      );
    }
    return AppBrandingModel(
      appTitle: map['appTitle'] ?? 'AMTPL',
      logoUrl: map['logoUrl'],
      logoPath: map['logoPath'],
      displayMode: displayMode,
      logoWidth: map['logoWidth']?.toDouble(),
      logoHeight: map['logoHeight']?.toDouble(),
      aspectRatio: map['aspectRatio']?.toDouble(),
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
      'appTitle': appTitle,
      'logoUrl': logoUrl,
      'logoPath': logoPath,
      'displayMode': displayMode.toString().split('.').last,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
      if (logoWidth != null) 'logoWidth': logoWidth,
      if (logoHeight != null) 'logoHeight': logoHeight,
      if (aspectRatio != null) 'aspectRatio': aspectRatio,
      if (fileSizeBytes != null) 'fileSizeBytes': fileSizeBytes,
      if (imageFormat != null) 'imageFormat': imageFormat,
    };
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'appTitle': appTitle,
      'logoUrl': logoUrl,
      'logoPath': logoPath,
      'displayMode': displayMode.toString().split('.').last,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
      if (logoWidth != null) 'logoWidth': logoWidth,
      if (logoHeight != null) 'logoHeight': logoHeight,
      if (aspectRatio != null) 'aspectRatio': aspectRatio,
      if (fileSizeBytes != null) 'fileSizeBytes': fileSizeBytes,
      if (imageFormat != null) 'imageFormat': imageFormat,
    };
  }
  AppBrandingModel copyWith({
    String? appTitle,
    String? logoUrl,
    String? logoPath,
    AppBrandingDisplayMode? displayMode,
    double? logoWidth,
    double? logoHeight,
    double? aspectRatio,
    int? fileSizeBytes,
    String? imageFormat,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return AppBrandingModel(
      appTitle: appTitle ?? this.appTitle,
      logoUrl: logoUrl ?? this.logoUrl,
      logoPath: logoPath ?? this.logoPath,
      displayMode: displayMode ?? this.displayMode,
      logoWidth: logoWidth ?? this.logoWidth,
      logoHeight: logoHeight ?? this.logoHeight,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      imageFormat: imageFormat ?? this.imageFormat,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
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
  factory AppBrandingModel.defaultBranding() {
    final now = DateTime.now();
    return AppBrandingModel(
      appTitle: 'AMTPL',
      displayMode: AppBrandingDisplayMode.textOnly,
      createdAt: now,
      lastUpdated: now,
      updatedBy: 'system',
    );
  }
  @override
  String toString() {
    return 'AppBrandingModel(title: $appTitle, displayMode: $displayMode, hasLogo: ${logoUrl != null})';
  }
}