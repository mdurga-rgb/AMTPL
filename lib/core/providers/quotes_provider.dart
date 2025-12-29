import 'package:flutter/material.dart';
import '../../models/motor_premium_response.dart';
import 'package:easy_localization/easy_localization.dart';
class Quote {
  final String quotationNumber;
  final DateTime createdAt;
  final MotorPremiumData? premiumData;
  final String status;
  final String? regNo;
  final String? vehicleMake;
  final String? vehicleModel;
  Quote({
    required this.quotationNumber,
    required this.createdAt,
    this.premiumData,
    this.status = 'Active',
    this.regNo,
    this.vehicleMake,
    this.vehicleModel,
  });
  Quote copyWith({
    String? status,
  }) {
    return Quote(
      quotationNumber: quotationNumber,
      createdAt: createdAt,
      premiumData: premiumData,
      status: status ?? this.status,
      regNo: regNo,
      vehicleMake: vehicleMake,
      vehicleModel: vehicleModel,
    );
  }
}
class QuotesProvider extends ChangeNotifier {
  final List<Quote> _quotes = [];
  List<Quote> get quotes => List.unmodifiable(_quotes);
  List<Quote> get activeQuotes => _quotes.where((q) => q.status == 'active'.tr()).toList();
  void addQuote(Quote quote) {
    final existingIndex = _quotes.indexWhere(
      (q) => q.quotationNumber == quote.quotationNumber,
    );
    if (existingIndex != -1) {
      _quotes[existingIndex] = quote;
    } else {
      _quotes.insert(0, quote);
    }
    notifyListeners();
  }
  Quote? getQuoteByNumber(String quotationNumber) {
    try {
      return _quotes.firstWhere((q) => q.quotationNumber == quotationNumber);
    } catch (e) {
      return null;
    }
  }
  void cancelQuote(String quotationNumber) {
    final index = _quotes.indexWhere((q) => q.quotationNumber == quotationNumber);
    if (index != -1) {
      _quotes[index] = _quotes[index].copyWith(status: 'cancelled'.tr());
      notifyListeners();
    }
  }
  void removeQuote(String quotationNumber) {
    _quotes.removeWhere((q) => q.quotationNumber == quotationNumber);
    notifyListeners();
  }
}