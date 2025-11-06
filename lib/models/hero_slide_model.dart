import 'package:cloud_firestore/cloud_firestore.dart';

class HeroSlideModel {
  final String id;
  final String? imageUrl;
  final String title;
  final String subtitle;
  final bool isActive;
  final int displayDuration; // Duration in seconds
  final int order;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String updatedBy;

  const HeroSlideModel({
    required this.id,
    this.imageUrl,
    required this.title,
    required this.subtitle,
    this.isActive = true,
    this.displayDuration = 5,
    this.order = 0,
    required this.createdAt,
    required this.lastUpdated,
    required this.updatedBy,
  });

  // Create from Firestore map
  factory HeroSlideModel.fromMap(Map<String, dynamic> map) {
    return HeroSlideModel(
      id: map['id'] ?? '',
      imageUrl: map['imageUrl'],
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      isActive: map['isActive'] ?? true,
      displayDuration: map['displayDuration'] ?? 5,
      order: map['order'] ?? 0,
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      lastUpdated: map['lastUpdated'] != null 
          ? (map['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
      updatedBy: map['updatedBy'] ?? 'admin',
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'title': title,
      'subtitle': subtitle,
      'isActive': isActive,
      'displayDuration': displayDuration,
      'order': order,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
    };
  }

  // Copy with method
  HeroSlideModel copyWith({
    String? id,
    String? imageUrl,
    String? title,
    String? subtitle,
    bool? isActive,
    int? displayDuration,
    int? order,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return HeroSlideModel(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isActive: isActive ?? this.isActive,
      displayDuration: displayDuration ?? this.displayDuration,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  // Default slide
  factory HeroSlideModel.defaultSlide() {
    final now = DateTime.now();
    return HeroSlideModel(
      id: '',
      title: 'Welcome to Insurance',
      subtitle: 'Your trusted insurance partner',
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
