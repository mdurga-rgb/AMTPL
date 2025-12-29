import 'package:cloud_firestore/cloud_firestore.dart';
class PaymentConfigModel {
  final String id;
  final String merchantIdentifier;
  final String accessCode;
  final String shaRequestPhrase;
  final String shaResponsePhrase;
  final String shaType;
  final String environment;
  final String currency;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String? updatedBy;
  PaymentConfigModel({
    required this.id,
    required this.merchantIdentifier,
    required this.accessCode,
    required this.shaRequestPhrase,
    required this.shaResponsePhrase,
    required this.shaType,
    required this.environment,
    required this.currency,
    required this.createdAt,
    required this.lastUpdated,
    this.updatedBy,
  });
  static bool isValidEnvironment(String env) {
    return env == 'sandbox' || env == 'production';
  }
  static bool isValidShaType(String shaType) {
    return ['SHA256', 'SHA512', 'SHA1'].contains(shaType);
  }
  static bool isValidCurrency(String currency) {
    return currency.length == 3 && currency == currency.toUpperCase();
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'merchantIdentifier': merchantIdentifier,
      'accessCode': accessCode,
      'shaRequestPhrase': shaRequestPhrase,
      'shaResponsePhrase': shaResponsePhrase,
      'shaType': shaType,
      'environment': environment,
      'currency': currency,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
    };
  }
  factory PaymentConfigModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentConfigModel(
      id: data['id'] ?? doc.id,
      merchantIdentifier: data['merchantIdentifier'] ?? '',
      accessCode: data['accessCode'] ?? '',
      shaRequestPhrase: data['shaRequestPhrase'] ?? '',
      shaResponsePhrase: data['shaResponsePhrase'] ?? '',
      shaType: data['shaType'] ?? 'SHA256',
      environment: data['environment'] ?? 'sandbox',
      currency: data['currency'] ?? 'SAR',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedBy: data['updatedBy'],
    );
  }
  PaymentConfigModel copyWith({
    String? id,
    String? merchantIdentifier,
    String? accessCode,
    String? shaRequestPhrase,
    String? shaResponsePhrase,
    String? shaType,
    String? environment,
    String? currency,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return PaymentConfigModel(
      id: id ?? this.id,
      merchantIdentifier: merchantIdentifier ?? this.merchantIdentifier,
      accessCode: accessCode ?? this.accessCode,
      shaRequestPhrase: shaRequestPhrase ?? this.shaRequestPhrase,
      shaResponsePhrase: shaResponsePhrase ?? this.shaResponsePhrase,
      shaType: shaType ?? this.shaType,
      environment: environment ?? this.environment,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
  Map<String, dynamic> toUpdateMap() {
    return {
      'merchantIdentifier': merchantIdentifier,
      'accessCode': accessCode,
      'shaRequestPhrase': shaRequestPhrase,
      'shaResponsePhrase': shaResponsePhrase,
      'shaType': shaType,
      'environment': environment,
      'currency': currency,
      'lastUpdated': FieldValue.serverTimestamp(),
      'updatedBy': updatedBy,
    };
  }
  bool isValid() {
    return merchantIdentifier.isNotEmpty &&
        accessCode.isNotEmpty &&
        shaRequestPhrase.isNotEmpty &&
        shaResponsePhrase.isNotEmpty &&
        isValidShaType(shaType) &&
        isValidEnvironment(environment) &&
        isValidCurrency(currency);
  }
}