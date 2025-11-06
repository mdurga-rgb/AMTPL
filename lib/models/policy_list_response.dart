import 'policy_model.dart';
import 'status_response.dart';

class PolicyListResponse {
  final List<Policy>? policyList;
  final StatusResponse st;

  PolicyListResponse({this.policyList, required this.st});

  factory PolicyListResponse.fromJson(Map<String, dynamic> json) {
    return PolicyListResponse(
      policyList:
          json['PolicyList'] != null
              ? (json['PolicyList'] as List)
                  .map((e) => Policy.fromJson(e))
                  .toList()
              : null,
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'PolicyList': policyList?.map((e) => e.toJson()).toList(),
      'St': st.toJson(),
    };
  }

  bool get isSuccess => st.isSuccess;

  @override
  String toString() {
    return 'PolicyListResponse(policyList: ${policyList?.length} policies, isSuccess: $isSuccess)';
  }
}








