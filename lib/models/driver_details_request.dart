class DriverDetailsRequest {
  final String driverId;
  final String dob;

  DriverDetailsRequest({required this.driverId, required this.dob});

  Map<String, dynamic> toJson() {
    return {'DriverId': driverId, 'DOB': dob};
  }
}
