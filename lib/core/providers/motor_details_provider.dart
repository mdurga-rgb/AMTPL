import 'package:flutter/foundation.dart';
import '../../models/motor_details_response.dart';
import '../../models/motor_ddl_response.dart';
import '../utils/app_logger.dart';
class MotorDetailsProvider extends ChangeNotifier {
  MotorDetailsData? _motorDetails;
  bool _isLoading = false;
  String? _error;
  MotorDetailsData? get motorDetails => _motorDetails;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<DeductableItem>? get deductableList => _motorDetails?.deductableList;
  List<RepairItem>? get repairList => _motorDetails?.repairList;
  void setMotorDetails(MotorDetailsData? data) {
    _motorDetails = data;
    _error = null;
    notifyListeners();
  }
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void setError(String? error) {
    _error = error;
    _isLoading = false;
    notifyListeners();
  }
  void clear() {
    _motorDetails = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
  List<DropdownItem> getFilteredDeductibles(
    String? repairTypeCode,
    double? sumInsured,
  ) {
    AppLogger.d('🔍 [PROVIDER] getFilteredDeductibles called');
    AppLogger.d('🔍 [PROVIDER] deductableList count: ${deductableList?.length ?? 0}');
    AppLogger.d('🔍 [PROVIDER] repairTypeCode: $repairTypeCode');
    AppLogger.d('🔍 [PROVIDER] sumInsured: $sumInsured');
    if (deductableList == null || deductableList!.isEmpty) {
      AppLogger.d(
        '⚠️ [PROVIDER] deductableList is null or empty - returning empty list',
      );
      return [];
    }
    List<DeductableItem> filtered =
        deductableList!.where((item) {
          if (repairTypeCode != null) {
            final repairCode = int.tryParse(repairTypeCode);
            if (repairCode != null && item.agencyCode != repairCode) {
              return false;
            }
          }
          if (sumInsured != null) {
            final from = item.sumInsuredFrom ?? 0.0;
            final to = item.sumInsuredTo ?? double.infinity;
            if (sumInsured < from || sumInsured > to) {
              return false;
            }
          }
          return true;
        }).toList();
    AppLogger.d(
      '🔍 [PROVIDER] Filtered ${filtered.length} deductables from ${deductableList!.length} total',
    );
    final result =
        filtered.map((item) {
          return DropdownItem(
            code: item.deductableCode ?? '',
            descEn: item.deductableDescEn,
            descAr: item.deductableDescAr,
          );
        }).toList();
    AppLogger.d('🔍 [PROVIDER] Returning ${result.length} dropdown items');
    return result;
  }
}