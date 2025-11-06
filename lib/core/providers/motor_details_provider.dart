import 'package:flutter/foundation.dart';
import '../../models/motor_details_response.dart';
import '../../models/motor_ddl_response.dart';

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

  // Get filtered deductables based on repair type and sum insured
  List<DropdownItem> getFilteredDeductibles(
    String? repairTypeCode,
    double? sumInsured,
  ) {
    print('🔍 [PROVIDER] getFilteredDeductibles called');
    print('🔍 [PROVIDER] deductableList count: ${deductableList?.length ?? 0}');
    print('🔍 [PROVIDER] repairTypeCode: $repairTypeCode');
    print('🔍 [PROVIDER] sumInsured: $sumInsured');

    if (deductableList == null || deductableList!.isEmpty) {
      print(
        '⚠️ [PROVIDER] deductableList is null or empty - returning empty list',
      );
      return [];
    }

    // First filter by agency code (repair type)
    List<DeductableItem> filtered =
        deductableList!.where((item) {
          // If repairTypeCode is selected, match agency code
          if (repairTypeCode != null) {
            final repairCode = int.tryParse(repairTypeCode);
            if (repairCode != null && item.agencyCode != repairCode) {
              return false;
            }
          }

          // Filter by sum insured range
          if (sumInsured != null) {
            final from = item.sumInsuredFrom ?? 0.0;
            final to = item.sumInsuredTo ?? double.infinity;
            if (sumInsured < from || sumInsured > to) {
              return false;
            }
          }

          return true;
        }).toList();

    print(
      '🔍 [PROVIDER] Filtered ${filtered.length} deductables from ${deductableList!.length} total',
    );

    // Convert to DropdownItem
    final result =
        filtered.map((item) {
          return DropdownItem(
            code: item.deductableCode ?? '',
            descEn: item.deductableDescEn,
            descAr: item.deductableDescAr,
          );
        }).toList();

    print('🔍 [PROVIDER] Returning ${result.length} dropdown items');

    // If no results, this means either:
    // 1. The deductableList is empty (not returned by API)
    // 2. The filtering criteria don't match any items
    // In that case, return empty list (don't fall back to all deductibles)
    return result;
  }
}
