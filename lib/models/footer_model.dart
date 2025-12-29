import 'package:cloud_firestore/cloud_firestore.dart';
import 'footer_link_model.dart';
class FooterModel {
  final String id;
  final List<FooterLinkModel> links;
  final bool showLanguageSelector;
  final DateTime createdAt;
  final DateTime lastUpdated;
  FooterModel({
    required this.id,
    required this.links,
    this.showLanguageSelector = true,
    required this.createdAt,
    required this.lastUpdated,
  });
  List<FooterLinkModel> get activeLinks {
    final active = links.where((link) => link.isActive).toList();
    active.sort((a, b) => a.order.compareTo(b.order));
    return active;
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'links': links.map((link) => link.toMap()).toList(),
      'showLanguageSelector': showLanguageSelector,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
  factory FooterModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final linksData = data['links'] as List<dynamic>? ?? [];
    return FooterModel(
      id: data['id'] ?? doc.id,
      links: linksData
          .map((linkMap) => FooterLinkModel.fromMap(linkMap as Map<String, dynamic>))
          .toList(),
      showLanguageSelector: data['showLanguageSelector'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
  factory FooterModel.defaultFooter() {
    return FooterModel(
      id: 'default',
      links: [],
      showLanguageSelector: true,
      createdAt: DateTime.now(),
      lastUpdated: DateTime.now(),
    );
  }
  FooterModel copyWith({
    String? id,
    List<FooterLinkModel>? links,
    bool? showLanguageSelector,
    DateTime? createdAt,
    DateTime? lastUpdated,
  }) {
    return FooterModel(
      id: id ?? this.id,
      links: links ?? this.links,
      showLanguageSelector: showLanguageSelector ?? this.showLanguageSelector,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'links': links.map((link) => link.toMap()).toList(),
      'showLanguageSelector': showLanguageSelector,
      'lastUpdated': FieldValue.serverTimestamp(),
    };
  }
}