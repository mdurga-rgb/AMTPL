library;
import 'app_logger.dart';
String determineIdTypeFromIdentityNo(String identityNo) {
  if (identityNo.isEmpty) {
    AppLogger.d('⚠️ [ID_TYPE] Empty identity number, defaulting to I');
    return 'I';
  }
  final firstChar = identityNo[0];
  String idType;
  if (firstChar == '1') {
    idType = 'B';
  } else if (firstChar == '2') {
    idType = 'I';
  } else {
    idType = 'P';
  }
  AppLogger.d('🔍 [ID_TYPE] IdentityNo: $identityNo, First char: $firstChar, Determined ID type: $idType');
  return idType;
}