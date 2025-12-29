import 'policy_model.dart';
import 'status_response.dart';
import 'package:easy_localization/easy_localization.dart';
class PolicyListResponse {
  final List<Policy>? policyList;
  final StatusResponse st;
  PolicyListResponse({this.policyList, required this.st});
  factory PolicyListResponse.fromJson(Map<String, dynamic> json) {
    return PolicyListResponse(
      policyList:
          json['PolicyList'.tr()] != null
              ? (json['PolicyList'.tr()] as List)
                  .map((e) => Policy.fromJson(e))
                  .toList()
              : null,
      st: StatusResponse.fromJson(json['St'] ?? {}),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'PolicyList'.tr(): policyList?.map((e) => e.toJson()).toList(),
      'St': st.toJson(),
    };
  }
  bool get isSuccess => st.isSuccess;
  @override
  String toString() {
    return 'PolicyListResponse(policyList: ${policyList?.length} policies, isSuccess: $isSuccess)';
  }
}