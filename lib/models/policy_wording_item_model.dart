import 'package:cloud_firestore/cloud_firestore.dart';
class PolicyWordingItemModel {
  final String id;
  final String? imageUrl;
  final String? imagePath;
  final String title;
  final String buttonLabel;
  final String url;
  final int order;
  final DateTime createdAt;
  final DateTime lastUpdated;
  const PolicyWordingItemModel({
    required this.id,
    this.imageUrl,
    this.imagePath,
    required this.title,
    required this.buttonLabel,
    required this.url,
    this.order = 0,
    required this.createdAt,
    required this.lastUpdated,
  });
  factory PolicyWordingItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PolicyWordingItemModel.fromMap(data, doc.id);
  }
  factory PolicyWordingItemModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return PolicyWordingItemModel(
      id: docId ?? map['id'] ?? '',
      imageUrl: map['imageUrl'],
      imagePath: map['imagePath'],
      title: map['title'] ?? '',
      buttonLabel: map['buttonLabel'] ?? '',
      url: map['url'] ?? '',
      order: map['order'] ?? 0,
      createdAt:
          map['createdAt'] != null
              ? (map['createdAt'] as Timestamp).toDate()
              : DateTime.now(),
      lastUpdated:
          map['lastUpdated'] != null
              ? (map['lastUpdated'] as Timestamp).toDate()
              : DateTime.now(),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'title': title,
      'buttonLabel': buttonLabel,
      'url': url,
      'order': order,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'title': title,
      'buttonLabel': buttonLabel,
      'url': url,
      'order': order,
      'lastUpdated': FieldValue.serverTimestamp(),
    };
  }
  PolicyWordingItemModel copyWith({
    String? id,
    String? imageUrl,
    String? imagePath,
    String? title,
    String? buttonLabel,
    String? url,
    int? order,
    DateTime? createdAt,
    DateTime? lastUpdated,
  }) {
    return PolicyWordingItemModel(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      title: title ?? this.title,
      buttonLabel: buttonLabel ?? this.buttonLabel,
      url: url ?? this.url,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PolicyWordingItemModel &&
        other.id == id &&
        other.title == title &&
        other.url == url;
  }
  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ url.hashCode;
  }
  @override
  String toString() {
    return 'PolicyWordingItemModel(id: $id, title: $title, url: $url)';
  }
}