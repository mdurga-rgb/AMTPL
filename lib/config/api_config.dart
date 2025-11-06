class ApiConfig {
  // ============================================
  // SINGLE SOURCE OF TRUTH - Change here only!
  // ============================================
  static const String baseUrl = 'https://www.apiamtpl.com/MobilAppAPI';
  
  // Auto-extracted components (do not modify)
  static Uri get _baseUri => Uri.parse(baseUrl);
  static String get protocol => _baseUri.scheme; // 'http' or 'https'
  static String get host => _baseUri.host; // 'www.apiamtpl.com'
  static String get path => _baseUri.path; // '/MobilAppAPI'
  static bool get isSecure => protocol == 'https';
  
  // Full URLs for different services (auto-generated)
  static String get authBaseUrl => '$baseUrl/api/Auth';
  static String get quoteBaseUrl => '$baseUrl/api/Quote';
  static String get endorsementsBaseUrl => '$baseUrl/api/Endorsements';
  
  // Auth endpoints
  static String get loginEndpoint => '/api/Auth/Login';
  static String get loginVerifyOtpEndpoint => '/api/Auth/LoginVerifyOTP';
  static String get addRegistrationEndpoint => '/api/Auth/AddRegistration';
  
  // Quote endpoints
  static String get getPoliciesEndpoint => '/api/Quote/GetPolicies';
  static String get getProposalsEndpoint => '/api/Quote/GetProposals';
  static String get getMotorPremiumEndpoint => '/api/Quote/GetMotorPremium';
  static String get getMotorDetailsEndpoint => '/api/Quote/GetMotorDetails';
  static String get getDriverDetailsEndpoint => '/api/Quote/GetDriverDetails';
  static String get getDdlMotorEndpoint => '/api/Quote/GetDDLMotor';
  static String get getDdlMedmalEndpoint => '/api/Quote/GetDDLMedmal';
  static String get getDetailsMedmalEndpoint => '/api/Quote/GetDetailsMedmal';
  static String get getMedmalPremiumEndpoint => '/api/Quote/GetMedmalPremium';
  static String get saveMedmalQuoteEndpoint => '/api/Quote/SaveMedmalQuote';
  static String get submitQuoteEndpoint => '/api/Quote/SubmitQuote';
  static String get getDdlTravelEndpoint => '/api/Quote/GetDDLTravel';
  static String get getTravelPremiumEndpoint => '/api/Quote/GetTravelPremium';
  static String get getInsuredInfoTravelEndpoint => '/api/Quote/GetInsuredInfoTravel';
  
  // Endorsement endpoints
  static String get getChangeInGeneralInfoEndpoint => '/api/Endorsements/GetChangeInGeneralInfo';
  static String get submitChangeInGeneralInfoEndpoint => '/api/Endorsements/SubmitChangeInGeneralInfo';
  static String get motorCancellationRequestEndpoint => '/api/Endorsements/MotorCancellationRequest';
  static String get motorCancellationSubmitEndpoint => '/api/Endorsements/MotorCancellationSubmit';
  static String get medmalCancellationRequestEndpoint => '/api/Endorsements/MedmalCancellationRequest';
  static String get medmalCancellationSubmitEndpoint => '/api/Endorsements/MedmalCancellationSubmit';
  static String get updateSequenceNoEndpoint => '/api/Endorsements/UpdateSequenceNo';
  static String get changeinHospitalAndProfessionEndpoint => '/api/Endorsements/ChangeinHospitalAndProfession';
  
  // Full endpoint URLs (for services using http package)
  static String get fullLoginUrl => '$baseUrl$loginEndpoint';
  static String get fullQuoteBaseUrl => quoteBaseUrl;
  
  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Timeout settings
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  
  // Android Network Security Config generation
  static String generateNetworkSecurityConfig() {
    return '''<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    ${isSecure ? '<!-- Using HTTPS - secure connection -->' : '<!-- Allow cleartext traffic only for specific API domain -->'}
    <domain-config cleartextTrafficPermitted="${!isSecure}">
        <domain includeSubdomains="false">$host</domain>
    </domain-config>
</network-security-config>''';
  }
}
