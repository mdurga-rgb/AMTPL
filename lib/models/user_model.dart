import 'package:hive/hive.dart';
part 'user_model.g.dart';
@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final String? regno;
  @HiveField(1)
  final String? iqamaNo;
  @HiveField(2)
  final String? insuredName;
  @HiveField(3)
  final String? insuredNameAr;
  @HiveField(4)
  final String? mobileNo;
  @HiveField(5)
  final String? emailId;
  @HiveField(6)
  final String? identityNo;
  @HiveField(7)
  final String? language;
  @HiveField(8)
  final String? lastVisited;
  @HiveField(9)
  final DateTime? createdAt;
  UserModel({
    this.regno,
    this.iqamaNo,
    this.insuredName,
    this.insuredNameAr,
    this.mobileNo,
    this.emailId,
    this.identityNo,
    this.language,
    this.lastVisited,
    this.createdAt,
  });
  String get displayName {
    if (insuredName != null && insuredName!.isNotEmpty) {
      return insuredName!;
    }
    if (insuredNameAr != null && insuredNameAr!.isNotEmpty) {
      return insuredNameAr!;
    }
    return 'User';
  }
  String getNameByLanguage(bool isArabic) {
    if (isArabic) {
      if (insuredNameAr != null && insuredNameAr!.isNotEmpty) {
        return insuredNameAr!;
      }
      if (insuredName != null && insuredName!.isNotEmpty) {
        return insuredName!;
      }
    } else {
      if (insuredName != null && insuredName!.isNotEmpty) {
        return insuredName!;
      }
      if (insuredNameAr != null && insuredNameAr!.isNotEmpty) {
        return insuredNameAr!;
      }
    }
    return 'N/A';
  }
  String get initials {
    final name = displayName;
    if (name == 'User') return 'U';
    final words = name.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }
  bool get hasCompleteProfile {
    return regno != null &&
        iqamaNo != null &&
        mobileNo != null &&
        emailId != null &&
        identityNo != null;
  }
  UserModel copyWith({
    String? regno,
    String? iqamaNo,
    String? insuredName,
    String? insuredNameAr,
    String? mobileNo,
    String? emailId,
    String? identityNo,
    String? language,
    String? lastVisited,
    DateTime? createdAt,
  }) {
    return UserModel(
      regno: regno ?? this.regno,
      iqamaNo: iqamaNo ?? this.iqamaNo,
      insuredName: insuredName ?? this.insuredName,
      insuredNameAr: insuredNameAr ?? this.insuredNameAr,
      mobileNo: mobileNo ?? this.mobileNo,
      emailId: emailId ?? this.emailId,
      identityNo: identityNo ?? this.identityNo,
      language: language ?? this.language,
      lastVisited: lastVisited ?? this.lastVisited,
      createdAt: createdAt ?? this.createdAt,
    );
  }
  @override
  String toString() {
    return 'UserModel(regno: $regno, iqamaNo: $iqamaNo, insuredName: $insuredName, mobileNo: $mobileNo, emailId: $emailId, identityNo: $identityNo)';
  }
}