import 'package:cloud_firestore/cloud_firestore.dart';
class PageModel {
  final String id;
  final String title;
  final String slug;
  final String content;
  final bool isActive;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String? updatedBy;
  PageModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.content,
    this.isActive = true,
    required this.createdAt,
    required this.lastUpdated,
    this.updatedBy,
  });
  static bool isValidSlug(String slug) {
    if (slug.isEmpty) return false;
    final regex = RegExp(r'^[a-z0-9-]+$');
    return regex.hasMatch(slug);
  }
  static String normalizeSlug(String input) {
    return input
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9-]'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'content': content,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
    };
  }
  factory PageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PageModel(
      id: data['id'] ?? doc.id,
      title: data['title'] ?? '',
      slug: data['slug'] ?? '',
      content: data['content'] ?? '',
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedBy: data['updatedBy'],
    );
  }
  PageModel copyWith({
    String? id,
    String? title,
    String? slug,
    String? content,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return PageModel(
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      content: content ?? this.content,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'title': title,
      'slug': slug,
      'content': content,
      'isActive': isActive,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
    };
  }
}