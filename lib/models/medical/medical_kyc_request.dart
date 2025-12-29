import 'medical_basic_quote_response.dart';
class MedicalKycRequest {
  final int regNo;
  final int quotationId;
  final List<CompanyDetails> companyDetails;
  final List<BoardMember>? boardMembers;
  final List<ShareHolder>? shareHolders;
  final List<AMLAnswer>? amlQuestions;
  MedicalKycRequest({
    required this.regNo,
    required this.quotationId,
    required this.companyDetails,
    this.boardMembers,
    this.shareHolders,
    this.amlQuestions,
  });
  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'QuotationId': quotationId,
      'CompanyDetails': companyDetails.map((e) => e.toJson()).toList(),
      'BoardMembers': boardMembers?.map((e) => e.toJson()).toList() ?? [],
      'ShareHolders': shareHolders?.map((e) => e.toJson()).toList() ?? [],
      'AMLQuestions': amlQuestions?.map((e) => e.toJson()).toList(),
    };
  }
}
class BoardMember {
  final String sponsorNo;
  final String name;
  final String identityNo;
  final String address;
  BoardMember({
    required this.sponsorNo,
    required this.name,
    required this.identityNo,
    required this.address,
  });
  Map<String, dynamic> toJson() {
    return {
      'SponsorNo': sponsorNo,
      'Name': name,
      'IdentityNo': identityNo,
      'Address': address,
    };
  }
}
class ShareHolder {
  final String sponsorNo;
  final String name;
  final String address;
  final String sharePercentage;
  ShareHolder({
    required this.sponsorNo,
    required this.name,
    required this.address,
    required this.sharePercentage,
  });
  Map<String, dynamic> toJson() {
    return {
      'SponsorNo': sponsorNo,
      'Name': name,
      'Address': address,
      'SharePercentage': sharePercentage,
    };
  }
}
class AMLAnswer {
  final String sponsorNo;
  final String qNo;
  final String answer;
  AMLAnswer({
    required this.sponsorNo,
    required this.qNo,
    required this.answer,
  });
  Map<String, dynamic> toJson() {
    return {
      'SponsorNo': sponsorNo,
      'QNo': qNo,
      'Answer': answer,
    };
  }
}