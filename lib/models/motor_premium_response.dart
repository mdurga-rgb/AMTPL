class MotorPremiumResponse {
  final bool success;
  final String? message;
  final MotorPremiumData? data;
  final String? error;

  MotorPremiumResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });

  factory MotorPremiumResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 [MOTOR_PREMIUM_RESPONSE] Parsing JSON: $json');

    bool success = false;
    String? error;

    // Check for status code
    if (json.containsKey('St')) {
      final status = json['St'];
      if (status is Map<String, dynamic>) {
        final statusCode = status['StatusCode'];
        if (statusCode == 'S' || statusCode == 'Success') {
          success = true;
        } else {
          success = true; // Allow data extraction even with error status
          error = status['StatusDesc'] ?? 'API Warning';
        }
      }
    } else {
      success = true; // Assume success if no error status
    }

    if (!success) {
      error = error ?? json['error'] ?? json['message'] ?? 'Unknown error';
    }

    // Try to get data from different possible locations
    Map<String, dynamic>? dataJson;

    if (json.containsKey('data') && json['data'] != null) {
      dataJson = json['data'];
      print('🔍 [MOTOR_PREMIUM_RESPONSE] Found data field');
    } else if (json.containsKey('result') && json['result'] != null) {
      dataJson = json['result'];
      print('🔍 [MOTOR_PREMIUM_RESPONSE] Found result field');
    } else {
      // Use entire JSON as data (common for this API structure)
      dataJson = json;
      print('🔍 [MOTOR_PREMIUM_RESPONSE] Using entire JSON');
    }

    return MotorPremiumResponse(
      success: success,
      message: json['message'],
      data:
          success && dataJson != null
              ? MotorPremiumData.fromJson(dataJson)
              : null,
      error: error,
    );
  }
}

class MotorPremiumData {
  // Proposal Information
  final String? proposalNo;
  final String? quoteReference;

  // Premium Breakdown
  final double? thirdPartyLiability;
  final double? grossPremium;
  final double? ncdAmount;
  final double? ncdPercentage;
  final double? totalExcludingVat;
  final double? vatAmount;
  final double? vatPercentage;
  final double? totalIncludingVat;

  // Cover Information
  final List<Map<String, dynamic>>? mandatoryCovers;
  final List<Map<String, dynamic>>? additionalCovers;

  // Legacy fields for backwards compatibility
  final double? premiumAmount;
  final double? totalAmount;
  final Map<String, dynamic>? rawData;

  MotorPremiumData({
    this.proposalNo,
    this.quoteReference,
    this.thirdPartyLiability,
    this.grossPremium,
    this.ncdAmount,
    this.ncdPercentage,
    this.totalExcludingVat,
    this.vatAmount,
    this.vatPercentage,
    this.totalIncludingVat,
    this.mandatoryCovers,
    this.additionalCovers,
    this.premiumAmount,
    this.totalAmount,
    this.rawData,
  });

  factory MotorPremiumData.fromJson(Map<String, dynamic> json) {
    print('🔍 [MOTOR_PREMIUM_DATA] Parsing data: $json');
    print('🔍 [MOTOR_PREMIUM_DATA] All keys: ${json.keys.toList()}');

    // Store raw data for inspection
    final rawData = Map<String, dynamic>.from(json);

    // Parse Proposal Number
    final String? proposalNo = json['ProposalNo']?.toString();

    // Parse Mandatory Covers
    List<Map<String, dynamic>>? mandatoryCovers;
    if (json['MandatoryCoversInfo'] != null) {
      try {
        mandatoryCovers =
            (json['MandatoryCoversInfo'] as List)
                .cast<Map<String, dynamic>>()
                .toList();
        print(
          '🔍 [MOTOR_PREMIUM_DATA] Parsed ${mandatoryCovers.length} mandatory covers',
        );
      } catch (e) {
        print('⚠️ [MOTOR_PREMIUM_DATA] Error parsing mandatory covers: $e');
        mandatoryCovers = [];
      }
    }

    // Parse Additional Covers
    List<Map<String, dynamic>>? additionalCovers;
    if (json['AdditionalCoversInfo'] != null) {
      try {
        additionalCovers =
            (json['AdditionalCoversInfo'] as List)
                .cast<Map<String, dynamic>>()
                .toList();
        print(
          '🔍 [MOTOR_PREMIUM_DATA] Parsed ${additionalCovers.length} additional covers',
        );
      } catch (e) {
        print('⚠️ [MOTOR_PREMIUM_DATA] Error parsing additional covers: $e');
        additionalCovers = [];
      }
    }

    // Extract premium amounts from mandatory covers
    double? thirdPartyLiability;
    double grossPremium = 0.0;
    double ncdAmount = 0.0;
    double? ncdPercentage;
    double vatAmount = 0.0;
    double? vatPercentage;
    double? totalExcludingVat;
    double? totalIncludingVat;

    // Extract Third Party liability specifically (first mandatory cover)
    if (mandatoryCovers != null && mandatoryCovers.isNotEmpty) {
      final firstCover = mandatoryCovers[0];
      final coverDescription =
          firstCover['CoverDescription']?.toString().toLowerCase() ?? '';
      final coverDescriptionAr =
          firstCover['CoverDescription_Ar']?.toString() ?? '';

      // Check if first cover is Third Party
      if (coverDescription.contains('third party') ||
          coverDescriptionAr.contains('طرف ثالث') ||
          coverDescriptionAr.contains('المسؤولية المدنية')) {
        thirdPartyLiability = firstCover['Price']?.toDouble();
        print(
          '🔍 [MOTOR_PREMIUM_DATA] Third Party Price: $thirdPartyLiability',
        );
      }
    }

    // Calculate totals by summing ALL mandatory covers
    if (mandatoryCovers != null && mandatoryCovers.isNotEmpty) {
      for (var cover in mandatoryCovers) {
        final price = cover['Price']?.toDouble() ?? 0.0;
        final vat = cover['Vat_Amount']?.toDouble() ?? 0.0;
        final ncd = cover['NCDAmount']?.toDouble() ?? 0.0;

        grossPremium += price;
        vatAmount += vat;
        ncdAmount += ncd;

        print(
          '🔍 [MOTOR_PREMIUM_DATA] Cover: ${cover['CoverDescription']} - Price: $price, VAT: $vat, NCD: $ncd',
        );
      }

      // Calculate ncdPercentage from first cover or calculate average
      if (mandatoryCovers.isNotEmpty) {
        final firstNcdPercent = mandatoryCovers[0]['NCDPercent']?.toDouble();
        ncdPercentage = firstNcdPercent;
      }

      // Set standard VAT percentage
      vatPercentage = 15.0;

      // Calculate totals
      totalExcludingVat = grossPremium - ncdAmount;
      totalIncludingVat = totalExcludingVat + vatAmount;

      print('🔍 [MOTOR_PREMIUM_DATA] Calculated totals:');
      print('  - Gross Premium: $grossPremium');
      print('  - NCD Amount: $ncdAmount');
      print('  - Total Excluding VAT: $totalExcludingVat');
      print('  - VAT Amount: $vatAmount');
      print('  - Total Including VAT: $totalIncludingVat');
    }

    // Fallback to direct JSON fields if totals not calculated
    if (grossPremium == 0.0) {
      grossPremium = json['GrossPremium']?.toDouble() ?? 0.0;
    }
    if (ncdAmount == 0.0) {
      ncdAmount = json['NCDAmount']?.toDouble() ?? 0.0;
    }
    if (vatAmount == 0.0) {
      vatAmount = json['VATAmount']?.toDouble() ?? 0.0;
    }
    if (totalExcludingVat == null) {
      totalExcludingVat = json['TotalExcludingVAT']?.toDouble();
    }
    if (totalIncludingVat == null) {
      totalIncludingVat = json['TotalIncludingVAT']?.toDouble();
    }
    if (ncdPercentage == null) {
      ncdPercentage = json['NCDPercentage']?.toDouble();
    }
    if (vatPercentage == null) {
      vatPercentage = json['VATPercentage']?.toDouble();
    }

    // Legacy compatibility
    final premiumAmount = grossPremium;
    final totalAmount = totalIncludingVat;

    return MotorPremiumData(
      proposalNo: proposalNo,
      quoteReference: json['QuoteReference']?.toString(),
      thirdPartyLiability: thirdPartyLiability,
      grossPremium: grossPremium,
      ncdAmount: ncdAmount,
      ncdPercentage: ncdPercentage,
      totalExcludingVat: totalExcludingVat,
      vatAmount: vatAmount,
      vatPercentage: vatPercentage,
      totalIncludingVat: totalIncludingVat,
      mandatoryCovers: mandatoryCovers,
      additionalCovers: additionalCovers,
      premiumAmount: premiumAmount,
      totalAmount: totalAmount,
      rawData: rawData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'proposalNo': proposalNo,
      'quoteReference': quoteReference,
      'thirdPartyLiability': thirdPartyLiability,
      'grossPremium': grossPremium,
      'ncdAmount': ncdAmount,
      'ncdPercentage': ncdPercentage,
      'totalExcludingVat': totalExcludingVat,
      'vatAmount': vatAmount,
      'vatPercentage': vatPercentage,
      'totalIncludingVat': totalIncludingVat,
      'premiumAmount': premiumAmount,
      'totalAmount': totalAmount,
      'rawData': rawData,
    };
  }
}
