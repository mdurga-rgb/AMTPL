import 'package:cloud_firestore/cloud_firestore.dart';
enum FooterLinkType {
  internal,
  external,
}
class FooterLinkModel {
  final String id;
  final String label;
  final FooterLinkType linkType;
  final String? route;
  final String? url;
  final int order;
  final bool isActive;
  final DateTime createdAt;
  final DateTime lastUpdated;
  FooterLinkModel({
    required this.id,
    required this.label,
    required this.linkType,
    this.route,
    this.url,
    required this.order,
    this.isActive = true,
    required this.createdAt,
    required this.lastUpdated,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'linkType': linkType.name,
      'route': route,
      'url': url,
      'order': order,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
  factory FooterLinkModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FooterLinkModel(
      id: data['id'] ?? doc.id,
      label: data['label'] ?? '',
      linkType: _parseLinkType(data['linkType']),
      route: data['route'],
      url: data['url'],
      order: data['order'] ?? 0,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
  factory FooterLinkModel.fromMap(Map<String, dynamic> map) {
    return FooterLinkModel(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      linkType: _parseLinkType(map['linkType']),
      route: map['route'],
      url: map['url'],
      order: map['order'] ?? 0,
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (map['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
  static FooterLinkType _parseLinkType(dynamic value) {
    if (value == null) return FooterLinkType.internal;
    if (value is String) {
      return FooterLinkType.values.firstWhere(
        (e) => e.name == value,
        orElse: () => FooterLinkType.internal,
      );
    }
    return FooterLinkType.internal;
  }
  FooterLinkModel copyWith({
    String? id,
    String? label,
    FooterLinkType? linkType,
    String? route,
    String? url,
    int? order,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastUpdated,
  }) {
    return FooterLinkModel(
      id: id ?? this.id,
      label: label ?? this.label,
      linkType: linkType ?? this.linkType,
      route: route ?? this.route,
      url: url ?? this.url,
      order: order ?? this.order,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
  String get destination {
    if (linkType == FooterLinkType.external) {
      return url ?? '';
    }
    return route ?? '';
  }
}