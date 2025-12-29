import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/app_logger.dart';
class ApiConfigModel {
  final String id;
  final String domain;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String? updatedBy;
  ApiConfigModel({
    required this.id,
    required this.domain,
    required this.createdAt,
    required this.lastUpdated,
    this.updatedBy,
  });
  String get baseUrl => domain;
  static bool isValidDomain(String url) {
    try {
      final uri = Uri.parse(url);
      final hasValidScheme = uri.scheme == 'http' || uri.scheme == 'https';
      final hasHost = uri.host.isNotEmpty;
      return hasValidScheme && hasHost;
    } catch (e) {
      return false;
    }
  }
  String get protocol {
    try {
      return Uri.parse(domain).scheme;
    } catch (e) {
      return 'https';
    }
  }
  String get host {
    try {
      return Uri.parse(domain).host;
    } catch (e) {
      return '';
    }
  }
  bool get isSecure => protocol == 'https';
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'domain': domain,
      'baseUrl': baseUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
    };
  }
  factory ApiConfigModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    String domainValue;
    if (data['domain'] != null && data['domain'].toString().isNotEmpty) {
      domainValue = data['domain'] as String;
      AppLogger.d('ApiConfigModel: Using domain from Firestore: $domainValue');
    } else if (data['baseUrl'] != null && data['baseUrl'].toString().isNotEmpty) {
      final oldBaseUrl = data['baseUrl'] as String;
      AppLogger.d('ApiConfigModel: Migrating from baseUrl: $oldBaseUrl');
      try {
        final uri = Uri.parse(oldBaseUrl);
        domainValue = '${uri.scheme}://${uri.host}';
        AppLogger.d('ApiConfigModel: Extracted domain: $domainValue');
      } catch (e) {
        AppLogger.d('ApiConfigModel: Error parsing baseUrl: $e');
        throw FormatException(
          'Invalid baseUrl format in Firestore document. Please update the API configuration via the admin panel.',
        );
      }
    } else {
      throw StateError(
        'API configuration document exists but contains no domain or baseUrl. Please configure API settings via the admin panel.',
      );
    }
    final model = ApiConfigModel(
      id: data['id'] ?? doc.id,
      domain: domainValue,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedBy: data['updatedBy'],
    );
    AppLogger.d('ApiConfigModel: Created model with domain: ${model.domain}, baseUrl: ${model.baseUrl}');
    return model;
  }
  ApiConfigModel copyWith({
    String? id,
    String? domain,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return ApiConfigModel(
      id: id ?? this.id,
      domain: domain ?? this.domain,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'domain': domain,
      'baseUrl': baseUrl,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
    };
  }
  bool isValid() {
    return domain.isNotEmpty && isValidDomain(domain);
  }
}