import 'status_response.dart';
class PaymentRedirectionRequest {
  final String type;
  final String lob;
  final String quotationNo;
  final String policyNo;
  final String endorsementNo;
  final String ip;
  final String channel;
  final double? amount;
  final String? mobileNumber;
  final String? customerEmail;
  PaymentRedirectionRequest({
    required this.type,
    required this.lob,
    required this.quotationNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.ip,
    required this.channel,
    this.amount,
    this.mobileNumber,
    this.customerEmail,
  });
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'Type': type,
      'LOB': lob,
      'QuotationNo': quotationNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'IP': ip,
      'Channel': channel,
    };
    if (amount != null) {
      json['Amount'] = amount!.toStringAsFixed(2);
    }
    if (mobileNumber != null && mobileNumber!.isNotEmpty) {
      json['MobileNumber'] = mobileNumber;
    }
    if (customerEmail != null && customerEmail!.isNotEmpty) {
      json['CustomerEmail'] = customerEmail;
    }
    return json;
  }
}
class PaymentTabbyRequest {
  final String type;
  final String lob;
  final String quotationNo;
  final String policyNo;
  final String endorsementNo;
  final String ip;
  final String channel;
  PaymentTabbyRequest({
    required this.type,
    required this.lob,
    required this.quotationNo,
    required this.policyNo,
    required this.endorsementNo,
    required this.ip,
    required this.channel,
  });
  Map<String, dynamic> toJson() {
    return {
      'Type': type,
      'LOB': lob,
      'QuotationNo': quotationNo,
      'PolicyNo': policyNo,
      'EndorsementNo': endorsementNo,
      'IP': ip,
      'Channel': channel,
    };
  }
}
class PaymentInfo {
  final String merchantReference;
  final String orderDescription;
  final String returnUrlPayfort;
  final String language;
  final String? customerEmail;
  final String amount;
  final String paymentOption;
  final String accessCode;
  final String serviceCommand;
  final String merchantIdentifier;
  final String currency;
  final String signature;
  final String? mobileno;
  PaymentInfo({
    required this.merchantReference,
    required this.orderDescription,
    required this.returnUrlPayfort,
    required this.language,
    this.customerEmail,
    required this.amount,
    required this.paymentOption,
    required this.accessCode,
    required this.serviceCommand,
    required this.merchantIdentifier,
    required this.currency,
    required this.signature,
    this.mobileno,
  });
  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      merchantReference: json['merchant_reference'] ?? '',
      orderDescription: json['order_description'] ?? '',
      returnUrlPayfort: json['return_url_Payfort'] ?? json['return_url_Payfort'] ?? '',
      language: json['language'] ?? 'en',
      customerEmail: json['customer_email'],
      amount: json['amount'] ?? '',
      paymentOption: json['payment_option'] ?? '',
      accessCode: json['access_code'] ?? '',
      serviceCommand: json['service_command'] ?? '',
      merchantIdentifier: json['merchant_identifier'] ?? '',
      currency: json['currency'] ?? 'SAR',
      signature: json['signature'] ?? '',
      mobileno: json['Mobileno'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'merchant_reference': merchantReference,
      'order_description': orderDescription,
      'return_url_Payfort': returnUrlPayfort,
      'language': language,
      'customer_email': customerEmail,
      'amount': amount,
      'payment_option': paymentOption,
      'access_code': accessCode,
      'service_command': serviceCommand,
      'merchant_identifier': merchantIdentifier,
      'currency': currency,
      'signature': signature,
      'Mobileno': mobileno,
    };
  }
}
class PaymentRedirectionResponse {
  final StatusResponse st;
  final PaymentInfo payInfo;
  PaymentRedirectionResponse({
    required this.st,
    required this.payInfo,
  });
  factory PaymentRedirectionResponse.fromJson(Map<String, dynamic> json) {
    return PaymentRedirectionResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      payInfo: PaymentInfo.fromJson(json['PayInfo'] as Map<String, dynamic>),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'St': st.toJson(),
      'PayInfo': payInfo.toJson(),
    };
  }
}
class PaymentTabbyResponse {
  final StatusResponse st;
  final PaymentInfo payInfo;
  PaymentTabbyResponse({
    required this.st,
    required this.payInfo,
  });
  factory PaymentTabbyResponse.fromJson(Map<String, dynamic> json) {
    return PaymentTabbyResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      payInfo: PaymentInfo.fromJson(json['PayInfo'] as Map<String, dynamic>),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'St': st.toJson(),
      'PayInfo': payInfo.toJson(),
    };
  }
}
class PaymentStatusResponse {
  final StatusResponse st;
  final String? paymentStatus;
  final String? transactionId;
  PaymentStatusResponse({
    required this.st,
    this.paymentStatus,
    this.transactionId,
  });
  factory PaymentStatusResponse.fromJson(Map<String, dynamic> json) {
    return PaymentStatusResponse(
      st: StatusResponse.fromJson(json['St'] as Map<String, dynamic>),
      paymentStatus: json['PaymentStatus']?.toString(),
      transactionId: json['TransactionId']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'St': st.toJson(),
      'PaymentStatus': paymentStatus,
      'TransactionId': transactionId,
    };
  }
  bool get isSuccess => st.isSuccess && paymentStatus == 'Success';
}