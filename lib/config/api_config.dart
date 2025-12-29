class ApiConfig {
  static const String _hardcodedBaseUrl =
      'https://lbc.ggi-sa.com/MobilAppUatAPI';
  static String get domain {
    return _hardcodedBaseUrl;
  }
  static String get baseUrl {
    return _hardcodedBaseUrl;
  }
  static String get protocol {
    try {
      return Uri.parse(_hardcodedBaseUrl).scheme;
    } catch (e) {
      return 'https';
    }
  }
  static String get host {
    try {
      return Uri.parse(_hardcodedBaseUrl).host;
    } catch (e) {
      return '';
    }
  }
  static bool get isSecure => protocol == 'https';
  static String get authBaseUrl => '$baseUrl/api/Auth';
  static String get quoteBaseUrl => '$baseUrl/api/Quote';
  static String get endorsementsBaseUrl => '$baseUrl/api/Endorsements';
  static String get claimsBaseUrl => '$baseUrl/api/Claims';
  static String get medicalBaseUrl => '$baseUrl/api/Med';
  static String get loginEndpoint => '/api/Auth/Login';
  static String get loginVerifyOtpEndpoint => '/api/Auth/LoginVerifyOTP';
  static String get addRegistrationEndpoint => '/api/Auth/AddRegistration';
  static String get getPoliciesEndpoint => '/api/Quote/GetPolicies';
  static String get getProposalsEndpoint => '/api/Quote/GetProposals';
  static String get getMotorPremiumEndpoint => '/api/Quote/GetMotorPremium';
  static String get motorAddAdditionalCoversEndpoint =>
      '/api/Quote/MotorAddAdditionalCovers';
  static String get getMotorDetailsEndpoint => '/api/Quote/GetMotorDetails';
  static String get getDriverDetailsEndpoint => '/api/Quote/GetDriverDetails';
  static String get getDdlMotorEndpoint => '/api/Quote/GetDDLMotor';
  static String get getVehicleDdlEndpoint => '/api/Quote/GetVehicleDDL';
  static String get getDdlMedmalEndpoint => '/api/Quote/GetDDLMedmal';
  static String get getDetailsMedmalEndpoint => '/api/Quote/GetDetailsMedmal';
  static String get getMedmalPremiumEndpoint => '/api/Quote/GetMedmalPremium';
  static String get saveMedmalQuoteEndpoint => '/api/Quote/SaveMedmalQuote';
  static String get submitQuoteEndpoint => '/api/Quote/SubmitQuote';
  static String get getDdlTravelEndpoint => '/api/Quote/GetDDLTravel';
  static String get getTravelPremiumEndpoint => '/api/Quote/GetTravelPremium';
  static String get getInsuredInfoTravelEndpoint =>
      '/api/Quote/GetInsuredInfoTravel';
  static String get saveTravelQuoteEndpoint => '/api/Quote/SaveTravelQuote';
  static String get saveMotorQuoteEndpoint => '/api/Quote/SaveMotorQuote';
  static String get cancelProposalEndpoint => '/api/Quote/CancelProposal';
  static String get getDdlDomesticHelperEndpoint =>
      '/api/Quote/GetDDLDomesticHelper';
  static String get getDetailsDomesticHelperEndpoint =>
      '/api/Quote/GetDetailsDomesticHelper';
  static String get calculateDomesticHelperPremiumEndpoint =>
      '/api/Quote/CalculateDomesticHelperPremium';
  static String get submitDomesticHelperProposalEndpoint =>
      '/api/Quote/SubmitDomesticHelperProposal';
  static String get getDomesticHelperPremiumEndpoint =>
      '/api/Quote/GetDomesticHelperPremium';
  static String get saveDomesticHelperQuoteEndpoint =>
      '/api/Quote/SaveDomesticHelperQuote';
  static String get getChangeInGeneralInfoEndpoint =>
      '/api/Endorsements/GetChangeInGeneralInfo';
  static String get submitChangeInGeneralInfoEndpoint =>
      '/api/Endorsements/SubmitChangeInGeneralInfo';
  static String get getDDLEndorsementsEndpoint =>
      '/api/Endorsements/GetDDLEndorsements';
  static String get motorCancellationRequestEndpoint =>
      '/api/Endorsements/MotorCancellationRequest';
  static String get motorCancellationSubmitEndpoint =>
      '/api/Endorsements/MotorCancellationSubmit';
  static String get submitAddDriverEndpoint =>
      '/api/Endorsements/SubmitAddDriver';
  static String get medmalCancellationRequestEndpoint =>
      '/api/Endorsements/MedmalCancellationRequest';
  static String get medmalCancellationSubmitEndpoint =>
      '/api/Endorsements/MedmalCancellationSubmit';
  static String get travelCancellationRequestEndpoint =>
      '/api/Endorsements/TravelCancellationRequest';
  static String get travelCancellationSubmitEndpoint =>
      '/api/Endorsements/TravelCancellationSubmit';
  static String get updateSequenceNoEndpoint =>
      '/api/Endorsements/UpdateSequenceNo';
  static String get addNewEndorsementEndpoint => '/api/Med/AddNewEndorsement';
  static String get claimConfigEndpoint => '/api/Claims/claimconfig';
  static String get accidentDetailsEndpoint => '/api/Claims/accidentdetails';
  static String get claimRegisterEndpoint => '/api/Claims/claimregister';
  static String get claimUploadDocEndpoint => '/api/Claims/claimuploaddoc';
  static String get pendingDocsEndpoint => '/api/Claims/pendingdocs';
  static String get claimStatusEndpoint => '/api/Claims/claimstatus';
  static String get getClaimsByIdEndpoint => '/api/Claims/GetClaimsById';
  static String get getGeneralClaimsInfoEndpoint =>
      '/api/Claims/GetGeneralClaimsInfo';
  static String get submitGeneralClaimEndpoint =>
      '/api/Claims/SubmitGeneralClaim';
  static String get getGeneralClaimListEndpoint => '/api/Claims/GetClaimList';
  static String get getGeneralClaimDetailsEndpoint =>
      '/api/Claims/GetGeneralClaimDetails';
  static String get medicalIdentityNumbersEndpoint =>
      '/api/Claims/GetMedicalIdentityNumbers';
  static String get medicalPolicyNumbersEndpoint =>
      '/api/Claims/GetMedicalPolicyNumbers';
  static String get medicalCountriesEndpoint =>
      '/api/Claims/GetMedicalCountries';
  static String get medicalPatientDetailsEndpoint =>
      '/api/Claims/GetMedicalPatientDetails';
  static String get medicalClientTypesEndpoint =>
      '/api/Claims/GetMedicalClientTypes';
  static String get medicalCurrenciesEndpoint =>
      '/api/Claims/GetMedicalCurrencies';
  static String get medicalClaimSubmitEndpoint =>
      '/api/Claims/SubmitMedicalReimbursementClaim';
  static String get reimbClaimConfigDataEndpoint =>
      '/api/MedClaims/ReimbClaim_Config_Data';
  static String get policyDetailsMedicalEndpoint =>
      '/api/MedClaims/PolicyDetails_Medical';
  static String get reimbCreationEndpoint => '/api/MedClaims/ReimbCreation';
  static String get reimbClaimListEndpoint => '/api/MedClaims/ReimbClaimList';
  static String get reimbDetailsEndpoint => '/api/MedClaims/ReimbDetails';
  static String get reimbPendingDocsEndpoint =>
      '/api/MedClaims/ReimbPendingDocs';
  static String get reimbPendingUploadDocsEndpoint =>
      '/api/MedClaims/ReimbPendingUploadDocs';
  static String get bindInfoEndpoint => '/api/Med/BindInfo';
  static String get getCompanyDetailsEndpoint => '/api/Med/GetCompanyDetails';
  static String get basicQuoteSaveEndpoint => '/api/Med/BasicQuoteSave';
  static String get verifyMembersEndpoint => '/api/Med/VerifyMembers';
  static String get memberSaveEndpoint => '/api/Med/MemberSave';
  static String get getMemberDetailsEndpoint => '/api/Med/GetMemberDetails';
  static String get memberHdfSaveEndpoint => '/api/Med/MemberHDFSave';
  static String get premiumDetailsEndpoint => '/api/Med/PremiumDetails';
  static String get bindInfoEndEndpoint => '/api/Med/BindInfo_End';
  static String get verifyMembersEndEndpoint => '/api/Med/VerifyMembersEnd';
  static String get memberSaveEndEndpoint => '/api/Med/MemberSaveEnd';
  static String get memberHdfSaveEndEndpoint => '/api/Med/MemberHDFSaveEnd';
  static String get checkHdfCaseEndpoint => '/api/Med/CheckHDFCase';
  static String get premiumDetailsEndEndpoint => '/api/Med/PremiumDetailsEnd';
  static String get cancelEndorsementEndpoint => '/api/Med/CancelEndorsement';
  static String get kycSaveEndpoint => '/api/Med/KYCSave';
  static String get editQuoteEndpoint => '/api/Med/EditQuote';
  static String get getQuoteListEndpoint => '/api/Med/GetQuoteList';
  static String get getPolicyListEndpoint => '/api/Med/GetPolicyList';
  static String get cancelMedicalQuoteEndpoint => '/api/Med/QuoteCancel';
  static String get getBindInfoCorrectionEndEndpoint =>
      '/api/Med/GetBindInfoCorrectionEnd';
  static String get getSingleMemberEndEndpoint =>
      '/api/Med/GetSingleMember_End';
  static String get getBulkMembersCorrectionEndEndpoint =>
      '/api/Med/GetBulkMembersCorrection_End';
  static String get memberCorrectionVerifyEndEndpoint =>
      '/api/Med/MemberCorrectionVerify_End';
  static String get saveAndSubmitEndorsementCorrectionEndpoint =>
      '/api/Med/SaveAndSubmitEndorsement_Correction';
  static String get getBindInfoDeletionEndEndpoint =>
      '/api/Med/GetBindInfo_Deletion_End';
  static String get getMembersDeletionEndpoint => '/api/Med/GetMembers_End';
  static String get getAllMembersDeletionEndpoint =>
      '/api/Med/GetAllMembers_End';
  static String get removeMembersDeletionEndpoint =>
      '/api/Med/RemoveMembers_End';
  static String get memberDeletionVerifyEndpoint =>
      '/api/Med/MemberDeletionVerify_End';
  static String get saveAndSubmitEndorsementDeletionEndpoint =>
      '/api/Med/SaveAndSubmitEndorsement_Deletion';
  static String get removeMembersEndpoint => '/api/Med/RemoveMembers';
  static String get getRedirectionRequestEndpoint =>
      '/api/Payments/GetRedirectionRequest';
  static String get getTabbyRequestEndpoint => '/api/Payments/GetTabbyRequest';
  static String get checkPaymentStatusEndpoint =>
      '/api/Payments/CheckPaymentStatus';
  static String get submitComplaintEndpoint => '/api/General/SubmitComplaint';
  static String get fullLoginUrl => '$baseUrl$loginEndpoint';
  static String get fullQuoteBaseUrl => quoteBaseUrl;
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const bool useMockResponses = false;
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