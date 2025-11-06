class GetPoliciesRequest {
  final String identityNo;

  GetPoliciesRequest({required this.identityNo});

  Map<String, dynamic> toJson() {
    return {'IdentityNo': identityNo};
  }

  factory GetPoliciesRequest.fromJson(Map<String, dynamic> json) {
    return GetPoliciesRequest(identityNo: json['IdentityNo']);
  }

  @override
  String toString() {
    return 'GetPoliciesRequest(identityNo: $identityNo)';
  }
}








