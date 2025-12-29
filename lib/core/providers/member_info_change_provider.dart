import 'package:flutter/foundation.dart';
import '../services/medical_service.dart';
import '../../models/medical/medical_endorsement_models.dart';
import '../../models/medical/medical_bind_info_response.dart' show CityItem, ClassItem;
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class MemberInfoChangeProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  GetBindInfoCorrectionEndResponse? _bindInfoData;
  final List<MemberCorrectionItem> _selectedMembers = [];
  String? _regNo;
  String? _policyNo;
  String? _endorsementNo;
  bool _isVerified = false;
  int _lastAddedCount = 0;
  int _lastDuplicateCount = 0;
  String? _duplicateMessage;
  bool get isLoading => _isLoading;
  String? get error => _error;
  GetBindInfoCorrectionEndResponse? get bindInfoData => _bindInfoData;
  List<MemberCorrectionItem> get selectedMembers => _selectedMembers;
  String? get regNo => _regNo;
  String? get policyNo => _policyNo;
  String? get endorsementNo => _endorsementNo;
  bool get isVerified => _isVerified;
  int get lastAddedCount => _lastAddedCount;
  int get lastDuplicateCount => _lastDuplicateCount;
  String? get duplicateMessage => _duplicateMessage;
  List<EmployeeItem>? get employeeList => _bindInfoData?.employeeList;
  List<CCHIOccupationItem>? get occupations => _bindInfoData?.cchiOccupationsList;
  List<CityItem>? get cities => _bindInfoData?.cityDDL;
  List<ClassItem>? get classes => _bindInfoData?.classDDL;
  void _resetStateForNewContext() {
    _bindInfoData = null;
    _selectedMembers.clear();
    _isVerified = false;
    _resetAddTracking();
    _clearError();
  }
  void _resetAddTracking() {
    _lastAddedCount = 0;
    _lastDuplicateCount = 0;
    _duplicateMessage = null;
  }
  int _findMemberIndexByKey(MemberCorrectionItem member) {
    if (member.memberNo != null && member.memberNo!.isNotEmpty) {
      final idx = _selectedMembers.indexWhere((m) => m.memberNo == member.memberNo);
      if (idx != -1) return idx;
    }
    if (member.identityNo != null) {
      return _selectedMembers.indexWhere((m) => m.identityNo == member.identityNo);
    }
    return -1;
  }
  Future<bool> ensureDropdownDataLoaded() async {
    final hasOccupations = occupations?.isNotEmpty ?? false;
    final hasCities = cities?.isNotEmpty ?? false;
    if (hasOccupations && hasCities) {
      return true;
    }
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    if (_isLoading) {
      return hasOccupations || hasCities;
    }
    final success = await loadBindInfoCorrectionEnd();
    return success && ((occupations?.isNotEmpty ?? false) || (cities?.isNotEmpty ?? false));
  }
  void initialize({
    required String regNo,
    required String policyNo,
    required String endorsementNo,
  }) {
    final contextChanged = _regNo != regNo ||
        _policyNo != policyNo ||
        _endorsementNo != endorsementNo;
    if (contextChanged) {
      _resetStateForNewContext();
    }
    _regNo = regNo;
    _policyNo = policyNo;
    _endorsementNo = endorsementNo;
    notifyListeners();
  }
  Future<bool> loadBindInfoCorrectionEnd() async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final response = await MedicalService.getBindInfoCorrectionEnd(
        regNo: _regNo!,
        policyNo: _policyNo!,
        endorsementNo: _endorsementNo!,
      );
      if (response.success && response.data != null) {
        final data = response.data!;
        if (data.status?.statusCode == 'F') {
          final errorMessage = data.status?.statusDesc ??
              'Endorsement cannot be edited';
          AppLogger.d('❌ [BINDINFO_CORRECTION_END] Status code F - $errorMessage');
          _setError(errorMessage);
          _setLoading(false);
          return false;
        }
        _bindInfoData = data;
        _setLoading(false);
        return true;
      } else {
        final message =
            response.message ??
            'Unable to load member info. Please try again later.'.tr();
        _setError(message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  EmployeeItem? searchMemberByNumber(String memberNo) {
    if (_bindInfoData?.employeeList == null) {
      return null;
    }
    try {
      return _bindInfoData!.employeeList!.firstWhere(
        (employee) => employee.memberNo == memberNo,
      );
    } catch (e) {
      return null;
    }
  }
  String? getClassNameByCode(dynamic classCode) {
    if (classCode == null || _bindInfoData?.classDDL == null) return null;
    final code = classCode is int ? classCode : int.tryParse(classCode.toString());
    if (code == null) return null;
    try {
      return _bindInfoData!.classDDL!
          .firstWhere((c) => c.classCode == code)
          .className;
    } catch (_) {
      return null;
    }
  }
  Future<bool> getSingleMember(String memberNo) async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    _setLoading(true);
    _clearError();
    _resetAddTracking();
    try {
      final policyNoInt = int.tryParse(_policyNo!);
      if (policyNoInt == null) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      final response = await MedicalService.getSingleMemberEnd(
        regNo: _regNo!,
        policyNo: policyNoInt,
        endorsementNo: _endorsementNo!,
        memberNo: memberNo,
      );
      if (response.success && response.data != null && response.data!.member != null && response.data!.member!.isNotEmpty) {
        final member = response.data!.member!.first;
        final existingIndex = _findMemberIndexByKey(member);
        if (existingIndex != -1) {
          _selectedMembers[existingIndex] = member;
          _lastAddedCount = 0;
          _lastDuplicateCount = 1;
          _duplicateMessage =
              'Updated existing member ${member.memberNo ?? member.identityNo ?? ''}';
        } else {
          _selectedMembers.add(member);
          _lastAddedCount = 1;
          _lastDuplicateCount = 0;
          _duplicateMessage = null;
        }
        _isVerified = false;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to get member details');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> getMemberByIdentity(String identityNo) async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    _setLoading(true);
    _clearError();
    _resetAddTracking();
    try {
      final policyNoInt = int.tryParse(_policyNo!);
      if (policyNoInt == null) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      final response = await MedicalService.getSingleMemberEnd(
        regNo: _regNo!,
        policyNo: policyNoInt,
        endorsementNo: _endorsementNo!,
        memberNo: identityNo,
      );
      if (response.success && response.data != null && response.data!.member != null && response.data!.member!.isNotEmpty) {
        final member = response.data!.member!.first;
        final existingIndex = _findMemberIndexByKey(member);
        if (existingIndex != -1) {
          _selectedMembers[existingIndex] = member;
          _lastAddedCount = 0;
          _lastDuplicateCount = 1;
          _duplicateMessage =
              'Updated existing member ${member.memberNo ?? member.identityNo ?? ''}';
        } else {
          _selectedMembers.add(member);
          _lastAddedCount = 1;
          _lastDuplicateCount = 0;
          _duplicateMessage = null;
        }
        _isVerified = false;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to get member details');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> getBulkMembers(List<MemberCorrectionItem> memberList) async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    if (memberList.isEmpty) {
      _setError('Member list is empty'.tr());
      return false;
    }
    _setLoading(true);
    _clearError();
    _resetAddTracking();
    try {
      final policyNoInt = int.tryParse(_policyNo!);
      if (policyNoInt == null) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      final response = await MedicalService.getBulkMembersCorrectionEnd(
        regNo: _regNo!,
        policyNo: policyNoInt,
        endorsementNo: _endorsementNo!,
        memberList: memberList,
      );
      if (response.success && response.data != null && response.data!.member != null) {
        final memberNoIndex = <String, int>{};
        final identityIndex = <int, int>{};
        for (var i = 0; i < _selectedMembers.length; i++) {
          final existing = _selectedMembers[i];
          final memberNo = existing.memberNo;
          if (memberNo != null && memberNo.isNotEmpty && !memberNoIndex.containsKey(memberNo)) {
            memberNoIndex[memberNo] = i;
          }
          final identity = existing.identityNo;
          if (identity != null && !identityIndex.containsKey(identity)) {
            identityIndex[identity] = i;
          }
        }
        int addedCount = 0;
        int updatedCount = 0;
        for (final member in response.data!.member!) {
          final memberNo = member.memberNo;
          final identity = member.identityNo;
          int? existingIndex;
          if (memberNo != null && memberNo.isNotEmpty) {
            existingIndex = memberNoIndex[memberNo];
          }
          existingIndex ??= identity != null ? identityIndex[identity] : null;
          if (existingIndex != null) {
            _selectedMembers[existingIndex] = member;
            updatedCount++;
          } else {
            final newIndex = _selectedMembers.length;
            _selectedMembers.add(member);
            if (memberNo != null && memberNo.isNotEmpty) {
              memberNoIndex[memberNo] = newIndex;
            }
            if (identity != null) {
              identityIndex[identity] = newIndex;
            }
            addedCount++;
          }
        }
        _lastAddedCount = addedCount;
        _lastDuplicateCount = updatedCount;
        _duplicateMessage = updatedCount > 0
            ? 'Updated $updatedCount existing member(s) by Member/Identity'
            : null;
        if (addedCount > 0 || updatedCount > 0) {
          _isVerified = false;
        }
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to get bulk members');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> verifyMembers({bool isBorderToIqama = false}) async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    final membersToVerify = _selectedMembers.where((m) {
      final hasMemberNo = m.memberNo != null && m.memberNo!.isNotEmpty;
      final hasSno = m.sno != null;
      return hasMemberNo || hasSno;
    }).toList();
    _selectedMembers
      ..clear()
      ..addAll(membersToVerify);
    if (_selectedMembers.isEmpty) {
      _setError('No members to verify'.tr());
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final policyNoInt = int.tryParse(_policyNo!);
      if (policyNoInt == null) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      final membersWithClassName = membersToVerify.map((m) {
        final classNameValue = getClassNameByCode(m.className) ?? m.className;
        return m.copyWith(className: classNameValue);
      }).toList();
      final response = await MedicalService.memberCorrectionVerifyEnd(
        regNo: _regNo!,
        policyNo: policyNoInt,
        endorsementNo: _endorsementNo!,
        memberList: membersWithClassName,
        isBorderToIqama: isBorderToIqama,
      );
      if (response.success && response.data != null) {
        final isApiSuccess = response.data!.isSuccess;
        final errorMembers = response.data!.memberErrorList ?? [];
        final errorMemberMap = <String, MemberCorrectionItem>{};
        for (final errorMember in errorMembers) {
          final key = _memberKey(errorMember);
          if (key.isNotEmpty) {
            errorMemberMap[key] = errorMember;
          }
        }
        for (var i = 0; i < _selectedMembers.length; i++) {
          final member = _selectedMembers[i];
          final key = _memberKey(member);
          final errorMember = key.isNotEmpty ? errorMemberMap[key] : null;
          if (isApiSuccess) {
            _selectedMembers[i] = member.copyWith(isVerified: true);
          } else if (errorMember != null) {
            _selectedMembers[i] = member.copyWith(
              isVerified: errorMember.isVerified ?? false,
            );
          } else {
            _selectedMembers[i] = member.copyWith(isVerified: true);
          }
        }
        final allMembersVerified = _selectedMembers.isNotEmpty &&
            _selectedMembers.every((m) => m.isVerified == true);
        _isVerified = isApiSuccess || allMembersVerified;
        _syncEmployeeVerificationFlags();
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to verify members');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> verifySingleMember(
    MemberCorrectionItem member, {
    bool isBorderToIqama = false,
  }) async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    final index = _selectedMembers.indexWhere((m) {
      final sameMemberNo =
          member.memberNo != null && m.memberNo == member.memberNo;
      final sameSno = member.sno != null && m.sno == member.sno;
      return sameMemberNo || sameSno;
    });
    if (index == -1) {
      _setError('Member not found in selection');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final policyNoInt = int.tryParse(_policyNo!);
      if (policyNoInt == null) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      final classNameValue = getClassNameByCode(member.className) ?? member.className;
      final memberWithClassName = member.copyWith(className: classNameValue);
      final response = await MedicalService.memberCorrectionVerifyEnd(
        regNo: _regNo!,
        policyNo: policyNoInt,
        endorsementNo: _endorsementNo!,
        memberList: [memberWithClassName],
        isBorderToIqama: isBorderToIqama,
      );
      if (response.success && response.data != null) {
        final isApiSuccess = response.data!.isSuccess;
        final errorMembers = response.data!.memberErrorList ?? [];
        MemberCorrectionItem? errorMember;
        if (errorMembers.isNotEmpty) {
          final key = _memberKey(member);
          try {
            errorMember = errorMembers.firstWhere(
              (m) => _memberKey(m) == key,
            );
          } catch (_) {
            errorMember = null;
          }
        }
        if (isApiSuccess) {
          _selectedMembers[index] =
              _selectedMembers[index].copyWith(isVerified: true);
        } else if (errorMember != null) {
          _selectedMembers[index] = _selectedMembers[index].copyWith(
            isVerified: errorMember.isVerified ?? false,
          );
        } else {
          _selectedMembers[index] =
              _selectedMembers[index].copyWith(isVerified: true);
        }
        final allMembersVerified = _selectedMembers.isNotEmpty &&
            _selectedMembers.every((m) => m.isVerified == true);
        _isVerified = isApiSuccess || allMembersVerified;
        _syncEmployeeVerificationFlags();
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to verify members');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> submitEndorsement({bool isBorderToIqama = false}) async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    if (_selectedMembers.isEmpty) {
      _setError('No members to submit'.tr());
      return false;
    }
    if (!_isVerified) {
      _setError('Please verify members before submitting');
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final policyNoInt = int.tryParse(_policyNo!);
      if (policyNoInt == null) {
        _setError('Invalid policy number');
        _setLoading(false);
        return false;
      }
      final response = await MedicalService.saveAndSubmitEndorsementCorrection(
        regNo: _regNo!,
        policyNo: policyNoInt,
        endorsementNo: _endorsementNo!,
        isBorderToIqama: isBorderToIqama,
      );
      if (response.success && response.data != null && response.data!.isSuccess) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.data?.statusDesc ?? response.message ?? 'Failed to submit endorsement');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  void removeMember(String identifier) {
    _selectedMembers.removeWhere((m) =>
        m.memberNo == identifier || m.identityNo?.toString() == identifier);
    _bindInfoData?.employeeList?.removeWhere((e) =>
        e.memberNo == identifier || e.identityNo?.toString() == identifier);
    _isVerified = false;
    notifyListeners();
  }
  Future<bool> removeMemberWithApi(String identifier) async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    final memberIndex = _selectedMembers.indexWhere((m) =>
        m.memberNo == identifier || m.identityNo?.toString() == identifier);
    if (memberIndex == -1) {
      _setError('Member not found in selection');
      return false;
    }
    final memberToDelete = _selectedMembers[memberIndex];
    _setLoading(true);
    _clearError();
    try {
      final response = await MedicalService.removeMembersDeletion(
        regNo: _regNo!,
        policyNo: _policyNo!,
        endorsementNo: _endorsementNo!,
        members: [memberToDelete],
        deleteType: 'Single',
      );
      if (response.success && response.data != null && response.data!.isSuccess) {
        _selectedMembers.removeAt(memberIndex);
        _bindInfoData?.employeeList?.removeWhere((e) =>
            e.memberNo == memberToDelete.memberNo ||
            e.identityNo == memberToDelete.identityNo);
        _isVerified = false;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        final errorMessage = response.data?.statusDesc ??
            response.message ??
            'Failed to remove member from backend';
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  Future<bool> removeAllMembersWithApi() async {
    if (_regNo == null || _policyNo == null || _endorsementNo == null) {
      _setError('RegNo, PolicyNo, and EndorsementNo are required');
      return false;
    }
    if (_selectedMembers.isEmpty) {
      _setError('No members to remove'.tr());
      return false;
    }
    _setLoading(true);
    _clearError();
    try {
      final response = await MedicalService.removeMembersDeletion(
        regNo: _regNo!,
        policyNo: _policyNo!,
        endorsementNo: _endorsementNo!,
        members: List<MemberCorrectionItem>.from(_selectedMembers),
        deleteType: 'ALL',
      );
      if (response.success && response.data != null && response.data!.isSuccess) {
        _selectedMembers.clear();
        _bindInfoData?.employeeList?.clear();
        _isVerified = false;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        final errorMessage = response.data?.statusDesc ??
            response.message ??
            'Failed to remove members from backend';
        _setError(errorMessage);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  void updateMember(MemberCorrectionItem updated) {
    var index = _findMemberIndexByKey(updated);
    if (index == -1) {
      index = _selectedMembers.indexWhere((m) {
        final sameMemberNo =
            updated.memberNo != null && m.memberNo == updated.memberNo;
        final sameSno = updated.sno != null && m.sno == updated.sno;
        return sameMemberNo || sameSno;
      });
    }
    if (index == -1) {
      return;
    }
    _selectedMembers[index] = updated.copyWith(isVerified: false);
    _isVerified = false;
    _syncEmployeeVerificationFlags();
    notifyListeners();
  }
  void clearMembers() {
    _selectedMembers.clear();
    _isVerified = false;
    notifyListeners();
  }
  String _memberKey(MemberCorrectionItem member) {
    if (member.memberNo != null && member.memberNo!.isNotEmpty) {
      return 'NO:${member.memberNo}';
    }
    if (member.identityNo != null) {
      return 'ID:${member.identityNo}';
    }
    if (member.sno != null) {
      return 'SNO:${member.sno}';
    }
    return '';
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
  void _clearError() {
    _error = null;
    notifyListeners();
  }
  void reset() {
    _bindInfoData = null;
    _selectedMembers.clear();
    _regNo = null;
    _policyNo = null;
    _endorsementNo = null;
    _isVerified = false;
    _clearError();
    notifyListeners();
  }
  void _syncEmployeeVerificationFlags() {
    final employees = _bindInfoData?.employeeList;
    if (employees == null || employees.isEmpty) return;
    for (var i = 0; i < employees.length; i++) {
      final employee = employees[i];
      MemberCorrectionItem? matchedMember;
      try {
        matchedMember = _selectedMembers.firstWhere(
          (m) =>
              (m.memberNo != null && m.memberNo == employee.memberNo) ||
              (m.sno != null && m.sno == employee.sno),
        );
      } catch (_) {
        matchedMember = null;
      }
      if (matchedMember?.isVerified != null) {
        employees[i] = employee.copyWith(
          isVerified: matchedMember!.isVerified,
        );
      }
    }
  }
}