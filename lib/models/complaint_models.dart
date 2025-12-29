import 'status_response.dart';
class SubmitComplaintRequest {
  final String? name;
  final String? city;
  final String? mobileNo;
  final String? regNo;
  final String? emailId;
  final String? complaintCategory;
  final String? notes;
  final String? complaintType;
  final String? imageExt;
  final String? imageBase64;
  SubmitComplaintRequest({
     this.name,
     this.city,
     this.mobileNo,
     this.regNo,
     this.emailId,
     this.complaintCategory,
     this.notes,
     this.complaintType,
    this.imageExt,
    this.imageBase64,
  });
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'Name': name,
      'City': city,
      'MobileNo': mobileNo,
      'RegNo': regNo,
      'EmailId': emailId,
      'ComplaintCategory': complaintCategory,
      'Notes': notes,
      'ComplaintType': complaintType,
    };
    if (imageExt != null) {
      json['ImageExt'] = imageExt;
    }
    if (imageBase64 != null) {
      json['ImageBase64'] = imageBase64;
    }
    return json;
  }
}
class SubmitComplaintResponse {
  final StatusResponse st;
  SubmitComplaintResponse({
    required this.st,
  });
  factory SubmitComplaintResponse.fromJson(Map<String, dynamic> json) {
    try {
      final stData = json['St'] ?? json['st'] ?? {};
      return SubmitComplaintResponse(
        st: StatusResponse.fromJson(stData is Map<String, dynamic> ? stData : {}),
      );
    } catch (e) {
      return SubmitComplaintResponse(
        st: StatusResponse(
          statusCode: 'E',
          statusDesc: 'Failed to parse response',
        ),
      );
    }
  }
  Map<String, dynamic> toJson() {
    return {
      'St': st.toJson(),
    };
  }
  bool get isSuccess => st.isSuccess;
}