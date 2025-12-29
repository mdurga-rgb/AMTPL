import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
class HomeInsuranceIconModel {
  final String id;
  final String insuranceType;
  final String? imageUrl;
  final String? imagePath;
  final String title;
  final String route;
  final bool isActive;
  final int order;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String updatedBy;
  final double? imageWidth;
  final double? imageHeight;
  final double? aspectRatio;
  final int? fileSizeBytes;
  final String? imageFormat;
  const HomeInsuranceIconModel({
    required this.id,
    required this.insuranceType,
    this.imageUrl,
    this.imagePath,
    required this.title,
    required this.route,
    this.isActive = true,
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
  factory HomeInsuranceIconModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HomeInsuranceIconModel.fromMap(data, doc.id);
  }
  factory HomeInsuranceIconModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    return HomeInsuranceIconModel(
      id: docId ?? map['id'] ?? '',
      insuranceType: map['insuranceType'] ?? '',
      imageUrl: map['imageUrl'],
      imagePath: map['imagePath'],
      title: map['title'] ?? '',
      route: map['route'] ?? '',
      isActive: map['isActive'] ?? true,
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
      'insuranceType': insuranceType,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'title': title,
      'route': route,
      'isActive': isActive,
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
      'insuranceType': insuranceType,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'title': title,
      'route': route,
      'isActive': isActive,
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
  HomeInsuranceIconModel copyWith({
    String? id,
    String? insuranceType,
    String? imageUrl,
    String? imagePath,
    String? title,
    String? route,
    bool? isActive,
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
    return HomeInsuranceIconModel(
      id: id ?? this.id,
      insuranceType: insuranceType ?? this.insuranceType,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      title: title ?? this.title,
      route: route ?? this.route,
      isActive: isActive ?? this.isActive,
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
  static String getDefaultTitle(String insuranceType) {
    switch (insuranceType) {
      case 'motor':
        return 'Motor Insurance'.tr();
      case 'travel':
        return 'Travel Insurance'.tr();
      case 'medmal':
        return 'MedMalpractice Insurance'.tr();
      case 'medical':
        return 'Medical Insurance'.tr();
      case 'domestic_helper':
        return 'Domestic Helper'.tr();
      case 'policy_wording':
        return 'Policy Wording'.tr();
      case 'complaint':
        return 'Complaint'.tr();
      default:
        return insuranceType;
    }
  }
  static String getDefaultRoute(String insuranceType) {
    switch (insuranceType) {
      case 'motor':
        return '/motor-registration';
      case 'travel':
        return '/travel';
      case 'medmal':
        return '/medmal';
      case 'medical':
        return '/medical';
      case 'domestic_helper':
        return '/domestic-helper';
      case 'policy_wording':
        return '/policy-wording';
      case 'complaint':
        return '/complaint';
      default:
        return '/dashboard';
    }
  }
  static String getAssetFallback(String insuranceType) {
    switch (insuranceType) {
      case 'motor':
        return 'homeicons/ggi/1.png';
      case 'travel':
        return 'homeicons/ggi/2.png';
      case 'medmal':
        return 'homeicons/green/3.png';
      case 'medical':
        return 'homeicons/green/4.png';
      case 'domestic_helper':
        return 'homeicons/green/domestic.png';
      case 'policy_wording':
        return 'homeicons/green/1.png';
      case 'complaint':
        return 'homeicons/green/1.png';
      default:
        return 'homeicons/green/1.png';
    }
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeInsuranceIconModel &&
        other.id == id &&
        other.insuranceType == insuranceType &&
        other.imageUrl == imageUrl &&
        other.title == title &&
        other.route == route &&
        other.isActive == isActive &&
        other.order == order;
  }
  @override
  int get hashCode {
    return id.hashCode ^
        insuranceType.hashCode ^
        imageUrl.hashCode ^
        title.hashCode ^
        route.hashCode ^
        isActive.hashCode ^
        order.hashCode;
  }
  @override
  String toString() {
    return 'HomeInsuranceIconModel(id: $id, insuranceType: $insuranceType, title: $title, isActive: $isActive)';
  }
}