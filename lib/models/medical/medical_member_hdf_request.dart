class MedicalMemberHdfRequest {
  final int quotationId;
  final List<MemberHdf> membersHdfList;
  final String height;
  final String weight;
  final String decision;
  MedicalMemberHdfRequest({
    required this.quotationId,
    required this.membersHdfList,
    required this.height,
    required this.weight,
    required this.decision,
  });
  Map<String, dynamic> toJson() {
    return {
      'QuotationId': quotationId,
      'MembersHDFList': membersHdfList.map((e) => e.toJson()).toList(),
      'Height': height,
      'Weight': weight,
      'Decision': decision,
    };
  }
}
class MemberHdf {
  final String identityNo;
  final int questionNo;
  final String? diagnosisDesc;
  final String? otherNotes;
  MemberHdf({
    required this.identityNo,
    required this.questionNo,
    this.diagnosisDesc,
    this.otherNotes,
  });
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'IdentityNo': identityNo,
      'QuestionNo': questionNo,
    };
    if (diagnosisDesc != null && diagnosisDesc!.isNotEmpty) {
      json['DiagnosisDesc'] = diagnosisDesc;
    }
    if (otherNotes != null && otherNotes!.isNotEmpty) {
      json['OtherNotes'] = otherNotes;
    }
    return json;
  }
}