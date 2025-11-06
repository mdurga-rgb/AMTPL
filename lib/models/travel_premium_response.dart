import 'status_response.dart';

class TravelPremiumResponse {
  final List<Map<String, dynamic>>? mandatoryCoversInfo;
  final List<Map<String, dynamic>>? additionalCoversInfo;
  final StatusResponse? status;

  TravelPremiumResponse({
    this.mandatoryCoversInfo,
    this.additionalCoversInfo,
    this.status,
  });

  factory TravelPremiumResponse.fromJson(Map<String, dynamic> json) {
    return TravelPremiumResponse(
      mandatoryCoversInfo: json['MandatoryCoversInfo'] != null
          ? List<Map<String, dynamic>>.from(json['MandatoryCoversInfo'])
          : null,
      additionalCoversInfo: json['AdditionalCoversInfo'] != null
          ? List<Map<String, dynamic>>.from(json['AdditionalCoversInfo'])
          : null,
      status: json['St'] != null ? StatusResponse.fromJson(json['St']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'MandatoryCoversInfo': mandatoryCoversInfo,
      'AdditionalCoversInfo': additionalCoversInfo,
      'St': status?.toJson(),
    };
  }

  bool get isSuccess => status?.statusCode == 'S';
  String? get errorMessage => status?.statusDesc;
}


