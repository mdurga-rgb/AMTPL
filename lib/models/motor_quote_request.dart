class MotorQuoteRequest {
  final String? regNo;
  final String? insuredIdNo;
  final String? makeCode;
  final String? modelCode;
  final String? year;
  final String? bodyTypeCode;
  final String? usageTypeCode;
  final String? plateNumber;
  final String? chassisNumber;
  final String? coverageType;
  final double? deductible;
  final bool? hasAdditionalCoverage;
  final String? additionalCoverageDetails;

  MotorQuoteRequest({
    this.regNo,
    this.insuredIdNo,
    this.makeCode,
    this.modelCode,
    this.year,
    this.bodyTypeCode,
    this.usageTypeCode,
    this.plateNumber,
    this.chassisNumber,
    this.coverageType,
    this.deductible,
    this.hasAdditionalCoverage,
    this.additionalCoverageDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'InsuredIdNo': insuredIdNo,
      'MakeCode': makeCode,
      'ModelCode': modelCode,
      'Year': year,
      'BodyTypeCode': bodyTypeCode,
      'UsageTypeCode': usageTypeCode,
      'PlateNumber': plateNumber,
      'ChassisNumber': chassisNumber,
      'CoverageType': coverageType,
      'Deductible': deductible,
      'HasAdditionalCoverage': hasAdditionalCoverage,
      'AdditionalCoverageDetails': additionalCoverageDetails,
    };
  }

  factory MotorQuoteRequest.fromJson(Map<String, dynamic> json) {
    return MotorQuoteRequest(
      regNo: json['RegNo'],
      insuredIdNo: json['InsuredIdNo'],
      makeCode: json['MakeCode'],
      modelCode: json['ModelCode'],
      year: json['Year'],
      bodyTypeCode: json['BodyTypeCode'],
      usageTypeCode: json['UsageTypeCode'],
      plateNumber: json['PlateNumber'],
      chassisNumber: json['ChassisNumber'],
      coverageType: json['CoverageType'],
      deductible: json['Deductible']?.toDouble(),
      hasAdditionalCoverage: json['HasAdditionalCoverage'],
      additionalCoverageDetails: json['AdditionalCoverageDetails'],
    );
  }

  // Helper method to validate required fields
  bool get isValid {
    return regNo != null &&
        insuredIdNo != null &&
        makeCode != null &&
        modelCode != null &&
        year != null &&
        bodyTypeCode != null &&
        usageTypeCode != null &&
        plateNumber != null &&
        coverageType != null;
  }

  // Helper method to get missing required fields
  List<String> get missingFields {
    List<String> missing = [];
    if (regNo == null) missing.add('RegNo');
    if (insuredIdNo == null) missing.add('InsuredIdNo');
    if (makeCode == null) missing.add('MakeCode');
    if (modelCode == null) missing.add('ModelCode');
    if (year == null) missing.add('Year');
    if (bodyTypeCode == null) missing.add('BodyTypeCode');
    if (usageTypeCode == null) missing.add('UsageTypeCode');
    if (plateNumber == null) missing.add('PlateNumber');
    if (coverageType == null) missing.add('CoverageType');
    return missing;
  }
}







