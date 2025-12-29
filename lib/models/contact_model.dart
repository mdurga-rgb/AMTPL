import 'package:cloud_firestore/cloud_firestore.dart';
class ContactModel {
  final String id;
  final String name;
  final String fieldValue;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String? createdBy;
  final bool isFooterContact;
  final String? iconName;
  ContactModel({
    required this.id,
    required this.name,
    required this.fieldValue,
    required this.createdAt,
    required this.lastUpdated,
    this.createdBy,
    this.isFooterContact = false,
    this.iconName,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'fieldValue': fieldValue,
      'phoneNumber': fieldValue,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'createdBy': createdBy,
      'isFooterContact': isFooterContact,
      'iconName': iconName,
    };
  }
  factory ContactModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final fieldValue = data['fieldValue'] ?? data['phoneNumber'] ?? '';
    return ContactModel(
      id: data['id'] ?? doc.id,
      name: data['name'] ?? '',
      fieldValue: fieldValue,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['createdBy'],
      isFooterContact: data['isFooterContact'] ?? false,
      iconName: data['iconName'] ?? (data['isFooterContact'] == true ? 'phone' : null),
    );
  }
  factory ContactModel.fromMap(Map<String, dynamic> map) {
    final fieldValue = map['fieldValue'] ?? map['phoneNumber'] ?? '';
    return ContactModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      fieldValue: fieldValue,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (map['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: map['createdBy'],
      isFooterContact: map['isFooterContact'] ?? false,
      iconName: map['iconName'],
    );
  }
  ContactModel copyWith({
    String? id,
    String? name,
    String? fieldValue,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? createdBy,
    bool? isFooterContact,
    String? iconName,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fieldValue: fieldValue ?? this.fieldValue,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      createdBy: createdBy ?? this.createdBy,
      isFooterContact: isFooterContact ?? this.isFooterContact,
      iconName: iconName ?? this.iconName,
    );
  }
}