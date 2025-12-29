import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import 'package:dio/dio.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/medical/medical_member_response.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/medical_service.dart';
import '../../models/medical/medical_member_request.dart'
    show MedicalMemberRequest;
import '../../models/medical/medical_member_request.dart'
    as request_models
    show HdfAnswer;
import '../../screens/widgets/medical_bottom_sheet_dropdown.dart';
import '../../core/utils/date_conversion_utils.dart';
import '../../core/utils/validators.dart';
import 'package:flutter/services.dart'
    show rootBundle, FilteringTextInputFormatter;
import 'dart:io';
import 'dart:typed_data';
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import '../../models/policy_model.dart';
import '../../models/medical/medical_endorsement_models.dart'
    show EmployeeItem, MemberHdfEnd;
import 'package:easy_localization/easy_localization.dart';
import '../../../core/utils/app_logger.dart';
import '../../screens/medical/download_helper_stub.dart'
    if (dart.library.html) '../../screens/medical/download_helper_web.dart'
    as download_helper;
class _RowData {
  final int rowIndex;
  final int identityNo;
  final int sponsorNo;
  final String sponsorNoStr;
  final String relation;
  final bool isMarried;
  final String classStr;
  final String mobileNo;
  final String dobStr;
  final String name;
  _RowData({
    required this.rowIndex,
    required this.identityNo,
    required this.sponsorNo,
    required this.sponsorNoStr,
    required this.relation,
    required this.isMarried,
    required this.classStr,
    required this.mobileNo,
    required this.dobStr,
    required this.name,
  });
}
class MemberAdditionScreen extends StatefulWidget {
  final String? policyNo;
  final String? endorsementNo;
  final bool isEditMode;
  final String? uwStatus;
  final bool isNewFlow;
  const MemberAdditionScreen({
    super.key,
    this.policyNo,
    this.endorsementNo,
    this.isEditMode = false,
    this.uwStatus,
    this.isNewFlow = false,
  });
  @override
  State<MemberAdditionScreen> createState() => _MemberAdditionScreenState();
}
class _MemberAdditionScreenState extends State<MemberAdditionScreen> {
  String _selectedMemberType = 'EMPLOYEE';
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _sponsorIdController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController();
  bool _isMarried = false;
  int? _selectedClassCode;
  int? _selectedRelationCode;
  int? _selectedEmployeeSponsorId;
  bool _hasAttemptedValidation = false;
  String? _additionTemplateUrl;
  Policy? _policy;
  String? _endorsementNo;
  bool _isLoadingPolicy = false;
  String? _policyError;
  bool _hasPendingEndorsement = false;
  bool _isCancelling = false;
  bool _isAlreadySubmittedForUW = false;
  bool get _isEditModeFromRoute =>
      (widget.endorsementNo != null && widget.endorsementNo!.isNotEmpty) ||
      widget.isEditMode;
  bool _isPendingUwStatus(String? uwStatus) {
    if (uwStatus == null || uwStatus.isEmpty) {
      return false;
    }
    final statusLower = uwStatus.toLowerCase().trim();
    final isPendingKeyword =
        statusLower.contains('pending') || statusLower.contains('pend');
    if (!isPendingKeyword) {
      return false;
    }
    final finalStates = [
      'closed',
      'clsd',
      'close',
      'approved',
      'approv',
      'approve',
      'completed',
      'complete',
      'cancelled',
      'cancel',
      'canc',
      'rejected',
      'reject',
      'final',
      'finalized',
      'finalize',
    ];
    final isFinal = finalStates.any(
      (finalState) =>
          statusLower == finalState || statusLower.contains(finalState),
    );
    return !isFinal;
  }
  bool _isHijriIdentity(String identity) {
    final trimmed = identity.trim();
    return trimmed.startsWith('1');
  }
  bool _isGregorianIdentity(String identity) {
    final trimmed = identity.trim();
    return trimmed.startsWith('2') || trimmed.startsWith('3');
  }
  String _formatHijriInput(String? value) {
    return DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(value) ??
        (value ?? '');
  }
  String _formatGregorianInput(String? value) {
    if (value == null || value.isEmpty) {
      return '';
    }
    final cleaned = value.contains('-') ? value.replaceAll('-', '/') : value;
    final parts = cleaned.split('/');
    if (parts.length == 3 && parts[0].length == 4) {
      final year = parts[0];
      final month = parts[1].padLeft(2, '0');
      final day = parts[2].padLeft(2, '0');
      return '$year/$month/$day';
    }
    try {
      final normalized = cleaned.replaceAll('/', '-');
      final parsed =
          DateConversionUtils.parseDateYYYYMMDD(normalized) ??
          DateConversionUtils.parseDateDDMMYYYY(normalized);
      if (parsed != null) {
        return DateConversionUtils.formatDateYYYYMMDD(
          parsed,
        ).replaceAll('-', '/');
      }
    } catch (_) {}
    return cleaned;
  }
  String _normalizeGregorianForBackend(String value) {
    final normalized = value.replaceAll('/', '-');
    final parsed =
        DateConversionUtils.parseDateYYYYMMDD(normalized) ??
        DateConversionUtils.parseDateDDMMYYYY(normalized);
    if (parsed != null) {
      return DateConversionUtils.formatDateYYYYMMDD(parsed);
    }
    return normalized;
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      if (!_isEditModeFromRoute) {
        final endorsementsProvider = Provider.of<EndorsementsProvider>(
          context,
          listen: false,
        );
        if (widget.isNewFlow) {
          AppLogger.d(
            '🆕 [MEMBER_ADDITION] New flow detected (isNewFlow=true) - forcing clear',
          );
          medicalProvider.setEndorsementContext(
            endorsementNo: null,
            policyNo: null,
            bindInfoEndData: null,
          );
          medicalProvider.clearMembers();
          endorsementsProvider.clearMemberAdditionList();
        } else {
          final hasExistingMembers =
              medicalProvider.memberList.isNotEmpty ||
              endorsementsProvider.memberAdditionList.isNotEmpty;
          final medicalEndorsementMatches =
              medicalProvider.endorsementNo != null &&
              medicalProvider.endorsementPolicyNo == widget.policyNo;
          final additionEndorsementMatches =
              endorsementsProvider.memberAdditionEndorsementNo != null &&
              endorsementsProvider.memberAdditionPolicyNo == widget.policyNo;
          final endorsementMatches =
              medicalEndorsementMatches || additionEndorsementMatches;
          if (hasExistingMembers && endorsementMatches) {
            AppLogger.d(
              '✅ [MEMBER_ADDITION] Preserving existing members (medical: ${medicalProvider.memberList.length}, addition: ${endorsementsProvider.memberAdditionList.length}) for policy ${widget.policyNo}',
            );
          } else {
            AppLogger.d(
              '🔄 [MEMBER_ADDITION] New flow - clearing endorsement context (medicalEndorsement: ${medicalProvider.endorsementNo}, additionEndorsement: ${endorsementsProvider.memberAdditionEndorsementNo})',
            );
            medicalProvider.setEndorsementContext(
              endorsementNo: null,
              policyNo: null,
              bindInfoEndData: null,
            );
            medicalProvider.clearMembers();
            endorsementsProvider.clearMemberAdditionList();
            AppLogger.d(
              '🔄 [MEMBER_ADDITION] Cleared member addition list for new flow',
            );
          }
        }
      }
      _loadPolicyDetails();
      _loadMemberDetails();
    });
  }
  @override
  void dispose() {
    _memberIdController.dispose();
    _sponsorIdController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    super.dispose();
  }
  Future<void> _loadPolicyDetails() async {
    if (widget.policyNo == null || widget.policyNo!.isEmpty) {
      setState(() {
        _policyError = 'Policy number is required'.tr();
      });
      return;
    }
    setState(() {
      _isLoadingPolicy = true;
      _policyError = null;
      _isAlreadySubmittedForUW = false;
    });
    try {
      final policiesProvider = Provider.of<PoliciesProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final policy = policiesProvider.policies.firstWhere(
        (p) => p.policyNo == widget.policyNo,
        orElse: () => Policy(policyNo: widget.policyNo),
      );
      setState(() {
        _policy = policy;
      });
      final endorsementsProvider = Provider.of<EndorsementsProvider>(
        context,
        listen: false,
      );
      if (_isEditModeFromRoute && widget.endorsementNo != null) {
        final existingEndorsementNo = widget.endorsementNo!;
        setState(() {
          _endorsementNo = existingEndorsementNo;
          _hasPendingEndorsement = false;
        });
        final regNo = authProvider.regNo ?? '';
        if (regNo.isEmpty) {
          setState(() {
            _policyError = 'Registration number not found';
            _isLoadingPolicy = false;
          });
          return;
        }
        final bindInfoSuccess = await endorsementsProvider.loadBindInfoEnd(
          regNo,
          widget.policyNo!,
          existingEndorsementNo,
        );
        if (!bindInfoSuccess) {
          setState(() {
            _policyError =
                endorsementsProvider.error ?? 'Failed to load policy details';
            _isLoadingPolicy = false;
          });
          return;
        }
      } else {
        final medicalProvider = Provider.of<MedicalProvider>(
          context,
          listen: false,
        );
        String? endorsementNo;
        if (!widget.isNewFlow &&
            medicalProvider.endorsementNo != null &&
            medicalProvider.endorsementPolicyNo == widget.policyNo) {
          endorsementNo = medicalProvider.endorsementNo;
          AppLogger.d(
            '✅ [LOAD_POLICY] Reusing existing endorsement number from medicalProvider: $endorsementNo for policy ${widget.policyNo}',
          );
          setState(() {
            _endorsementNo = endorsementNo;
            _hasPendingEndorsement = false;
            _additionTemplateUrl = endorsementsProvider.endoAddBulkUrl;
          });
        } else if (!widget.isNewFlow &&
            endorsementsProvider.memberAdditionEndorsementNo != null &&
            endorsementsProvider.memberAdditionPolicyNo == widget.policyNo) {
          endorsementNo = endorsementsProvider.memberAdditionEndorsementNo;
          AppLogger.d(
            '✅ [LOAD_POLICY] Reusing existing endorsement number from endorsementsProvider: $endorsementNo for policy ${widget.policyNo}',
          );
          setState(() {
            _endorsementNo = endorsementNo;
            _hasPendingEndorsement = false;
            _additionTemplateUrl = endorsementsProvider.endoAddBulkUrl;
          });
        } else {
          final regNoForEndorsement = authProvider.regNo ?? '';
          if (regNoForEndorsement.isEmpty) {
            setState(() {
              _policyError = 'Registration number is required'.tr();
              _isLoadingPolicy = false;
            });
            return;
          }
          final languageProvider = Provider.of<LanguageProvider>(
            context,
            listen: false,
          );
          await endorsementsProvider.initializeMemberAdditionEndorsement(
            regNoForEndorsement,
            widget.policyNo!,
            policiesProvider: policiesProvider,
            authProvider: authProvider,
            languageProvider: languageProvider,
          );
          endorsementNo = endorsementsProvider.memberAdditionEndorsementNo;
          if (endorsementNo == null || endorsementNo.isEmpty) {
            setState(() {
              _policyError =
                  endorsementsProvider.error ?? 'Failed to create endorsement';
              _isLoadingPolicy = false;
            });
            return;
          }
          setState(() {
            _endorsementNo = endorsementNo;
            _hasPendingEndorsement =
                endorsementsProvider.hasPendingMemberAdditionEndorsement;
            _additionTemplateUrl = endorsementsProvider.endoAddBulkUrl;
          });
          if (_hasPendingEndorsement) {
            setState(() {
              _isLoadingPolicy = false;
            });
            return;
          }
        }
        final regNo = authProvider.regNo ?? '';
        if (regNo.isEmpty) {
          setState(() {
            _policyError = 'Registration number not found';
            _isLoadingPolicy = false;
          });
          return;
        }
        final bindInfoSuccess = await endorsementsProvider.loadBindInfoEnd(
          regNo,
          widget.policyNo!,
          endorsementNo ?? '',
        );
        if (!bindInfoSuccess) {
          setState(() {
            _policyError =
                endorsementsProvider.error ?? 'Failed to load policy details';
            _isLoadingPolicy = false;
          });
          return;
        }
      }
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final bindInfoEndData = endorsementsProvider.bindInfoEndData;
      if (bindInfoEndData != null) {
        medicalProvider.setEndorsementContext(
          endorsementNo: _endorsementNo,
          policyNo: widget.policyNo!,
          bindInfoEndData: bindInfoEndData,
        );
        if (bindInfoEndData.companyDetails?.sponsorNo != null) {
          medicalProvider.setSponsorDetails(
            sponsorNo: bindInfoEndData.companyDetails!.sponsorNo,
          );
          AppLogger.d(
            '✅ [LOAD_POLICY] Set sponsor number from bindInfoEnd: ${bindInfoEndData.companyDetails!.sponsorNo}',
          );
        }
        if (bindInfoEndData.endDetails != null) {
          final endDetails = bindInfoEndData.endDetails!;
          setState(() {
            _policy = Policy(
              policyNo: endDetails.policyNo?.toString() ?? widget.policyNo!,
            );
          });
        }
        if (_isEditModeFromRoute &&
            bindInfoEndData.employeeList != null &&
            bindInfoEndData.employeeList!.isNotEmpty) {
          AppLogger.d(
            '🔄 [MEMBER_ADDITION_EDIT] Pre-populating members from BindInfo_End.employeeList',
          );
          medicalProvider.clearMembers();
          final classDDL = bindInfoEndData.classDDL ?? [];
          final mainSponsorNoStr = bindInfoEndData.companyDetails?.sponsorNo;
          final mainSponsorNo =
              mainSponsorNoStr != null && mainSponsorNoStr.isNotEmpty
                  ? (int.tryParse(mainSponsorNoStr) ?? 0)
                  : 0;
          final employeeIdentityNos = <int>{};
          for (final emp in bindInfoEndData.employeeList!) {
            if (emp.memberType == 'EMPLOYEE' && emp.identityNo != null) {
              employeeIdentityNos.add(emp.identityNo!);
            }
          }
          for (final employee in bindInfoEndData.employeeList!) {
            int? classCode;
            String className = employee.className ?? '';
            if (className.isNotEmpty && classDDL.isNotEmpty) {
              try {
                final classItem = classDDL.firstWhere(
                  (item) =>
                      item.className.toLowerCase().trim() ==
                      className.toLowerCase().trim(),
                  orElse:
                      () => classDDL.firstWhere(
                        (item) =>
                            item.className.toLowerCase().contains(
                              className.toLowerCase().trim(),
                            ) ||
                            className.toLowerCase().trim().contains(
                              item.className.toLowerCase(),
                            ),
                        orElse: () => throw StateError('Class not found'),
                      ),
                );
                classCode = classItem.classCode;
                className = classItem.className;
                AppLogger.d(
                  '✅ [MEMBER_ADDITION_EDIT] Mapped className "$employee.className" to classCode=$classCode for member ${employee.identityNo}',
                );
              } catch (e) {
                AppLogger.d(
                  '⚠️ [MEMBER_ADDITION_EDIT] Could not map className "$className" to classCode for member ${employee.identityNo}: $e',
                );
              }
            }
            int? sponsorNo;
            if (employee.sponsorId != null && employee.sponsorId!.isNotEmpty) {
              sponsorNo = int.tryParse(employee.sponsorId!);
              if (sponsorNo == null) {
                AppLogger.d(
                  '⚠️ [MEMBER_ADDITION_EDIT] Could not parse sponsorId "${employee.sponsorId}" to int for member ${employee.identityNo}',
                );
              }
            }
            if (employee.memberType == 'EMPLOYEE') {
              if (sponsorNo == null || sponsorNo == 0) {
                if (mainSponsorNo > 0) {
                  sponsorNo = mainSponsorNo;
                  AppLogger.d(
                    '🔧 [MEMBER_ADDITION_EDIT] Corrected EMPLOYEE ${employee.identityNo} sponsorNo from 0 to main sponsor $mainSponsorNo',
                  );
                } else {
                  AppLogger.d(
                    '⚠️ [MEMBER_ADDITION_EDIT] EMPLOYEE ${employee.identityNo} has no sponsorNo and main sponsor not available',
                  );
                }
              }
            } else if (employee.memberType == 'DEPENDENT') {
              if (sponsorNo == null ||
                  sponsorNo == 0 ||
                  !employeeIdentityNos.contains(sponsorNo)) {
                AppLogger.d(
                  '⚠️ [MEMBER_ADDITION_EDIT] DEPENDENT ${employee.identityNo} has invalid sponsorNo=$sponsorNo (should match an employee identity number)',
                );
                if (employeeIdentityNos.isNotEmpty) {
                  sponsorNo = employeeIdentityNos.first;
                  AppLogger.d(
                    '🔧 [MEMBER_ADDITION_EDIT] Corrected DEPENDENT ${employee.identityNo} sponsorNo to first employee $sponsorNo',
                  );
                }
              }
            }
            final hdfDDL = medicalProvider.getHdfDDL();
            final defaultHdfAnswers =
                hdfDDL.isNotEmpty
                    ? hdfDDL
                        .map(
                          (q) => HdfAnswer(
                            identityNo: employee.identityNo?.toString() ?? '',
                            questionNo: q.questionNo ?? 0,
                            diagnosisDesc: null,
                            otherNotes: null,
                          ),
                        )
                        .toList()
                    : <HdfAnswer>[];
            final member = Member(
              memberType: employee.memberType,
              idTypeCode: 1,
              identityNo: employee.identityNo,
              sponsorNo: sponsorNo,
              idExpiry: employee.identityExpiryDate ?? '',
              birthDateG: null,
              birthDateH: employee.dob,
              name: employee.name,
              className: className,
              classCode: classCode,
              relation: employee.relation,
              relationCode: employee.relationCode,
              genderCode: employee.genderCode ?? 1,
              nationalityCode: employee.nationalityCode ?? 1,
              occupationCode: employee.occupationCode ?? 1,
              maritalStatusCode: employee.maritalStatusCode ?? 0,
              mobileNo: employee.mobileNumber ?? '',
              buildingNo: employee.buildingNo ?? 0,
              street: employee.streetName ?? '',
              district: employee.districtName ?? '',
              cityCode: employee.cityCode ?? 0,
              zipCode: employee.postCode ?? 0,
              unitNo: 0,
              additionalNo: employee.additionalNo ?? 0,
              weight: employee.weight ?? 0.0,
              height: employee.height ?? 0.0,
              isVerified: employee.isVerified ?? false,
              maritalStatus: employee.maritalStatus,
              hdf: defaultHdfAnswers,
            );
            medicalProvider.addMember(member);
            AppLogger.d(
              '📋 [MEMBER_ADDITION_EDIT] ========== LOADED MEMBER FROM BACKEND ==========',
            );
            AppLogger.d('   IdentityNo: ${member.identityNo}');
            AppLogger.d('   MemberType: ${member.memberType}');
            AppLogger.d('   Name: ${member.name}');
            AppLogger.d(
              '   SponsorNo: ${member.sponsorNo} (original: ${employee.sponsorId}, corrected: $sponsorNo)',
            );
            AppLogger.d(
              '   Class: ${member.className} (code: ${member.classCode})',
            );
            AppLogger.d(
              '   Relation: ${member.relation} (code: ${member.relationCode})',
            );
            AppLogger.d('   GenderCode: ${member.genderCode}');
            AppLogger.d('   NationalityCode: ${member.nationalityCode}');
            AppLogger.d('   OccupationCode: ${member.occupationCode}');
            AppLogger.d(
              '   MaritalStatus: ${member.maritalStatus} (code: ${member.maritalStatusCode})',
            );
            AppLogger.d('   DOB (Hijri): ${member.birthDateH}');
            AppLogger.d('   IdExpiry: ${member.idExpiry}');
            AppLogger.d('   MobileNo: ${member.mobileNo}');
            AppLogger.d(
              '   Address - BuildingNo: ${member.buildingNo}, Street: ${member.street}, District: ${member.district}',
            );
            AppLogger.d(
              '   Address - CityCode: ${member.cityCode}, ZipCode: ${member.zipCode}, AdditionalNo: ${member.additionalNo}',
            );
            AppLogger.d(
              '   Physical - Weight: ${member.weight}, Height: ${member.height}',
            );
            AppLogger.d('   IsVerified: ${member.isVerified}');
            AppLogger.d('✅ [MEMBER_ADDITION_EDIT] Member added successfully');
          }
        }
      }
      setState(() {
        _isLoadingPolicy = false;
      });
    } catch (e) {
      setState(() {
        _policyError = 'Failed to load policy details: $e';
        _isLoadingPolicy = false;
      });
    }
  }
  Future<void> _loadMemberDetails() async {}
  Future<void> _saveAndAddMore() async {
    setState(() {
      _hasAttemptedValidation = true;
    });
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (_selectedClassCode == null || _selectedClassCode == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select insurance class'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final identityNo = int.tryParse(_memberIdController.text) ?? 0;
    String relationDescription = '';
    int relationCode = 1;
    if (_selectedMemberType == 'DEPENDENT') {
      if (_selectedEmployeeSponsorId == null &&
          _sponsorIdController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select an employee or enter Sponsor ID'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      if (_selectedEmployeeSponsorId == null &&
          _sponsorIdController.text.trim().isNotEmpty) {
        final validationError = Validators.validateDigits(
          _sponsorIdController.text.trim(),
          maxLen: 10,
          fieldName: 'Sponsor ID',
        );
        if (validationError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(validationError),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      }
      if (_selectedRelationCode == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select relation for dependent'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      relationCode = _selectedRelationCode!;
      final relationList = medicalProvider.getRelationDDL();
      final relationItem = relationList.firstWhere(
        (item) =>
            item.code == relationCode &&
            item.memberType.trim().toUpperCase() == 'DEPENDENT',
        orElse:
            () => RelationItem(
              code: relationCode,
              descEn: '',
              memberType: 'DEPENDENT',
            ),
      );
      relationDescription = relationItem.descEn;
    } else if (_selectedMemberType == 'EMPLOYEE') {
      final allRelations = medicalProvider.getRelationDDL();
      AppLogger.d(
        '🔍 [SAVE_MEMBER] Total relations in DDL: ${allRelations.length}',
      );
      AppLogger.d(
        '🔍 [SAVE_MEMBER] Relation memberTypes: ${allRelations.map((r) => '${r.code}:${r.memberType}').toList()}',
      );
      final employeeRelations =
          allRelations
              .where(
                (item) => item.memberType.trim().toUpperCase() == 'EMPLOYEE',
              )
              .toList();
      AppLogger.d(
        '🔍 [SAVE_MEMBER] Filtered EMPLOYEE relations: ${employeeRelations.length}',
      );
      if (employeeRelations.isNotEmpty) {
        AppLogger.d(
          '🔍 [SAVE_MEMBER] EMPLOYEE relations found: ${employeeRelations.map((r) => '${r.code}:${r.descEn}').toList()}',
        );
      } else {
        AppLogger.d(
          '❌ [SAVE_MEMBER] No EMPLOYEE relations found after filtering',
        );
      }
      if (employeeRelations.isNotEmpty) {
        try {
          final principalRelation = employeeRelations.firstWhere(
            (item) => item.code == 1,
          );
          relationCode = principalRelation.code;
          relationDescription = principalRelation.descEn;
        } catch (e) {
          try {
            final principalRelation = employeeRelations.firstWhere(
              (item) => item.descEn.toUpperCase() == 'PRINCIPAL',
            );
            relationCode = principalRelation.code;
            relationDescription = principalRelation.descEn;
          } catch (e2) {
            final firstRelation = employeeRelations.first;
            relationCode = firstRelation.code;
            relationDescription = firstRelation.descEn;
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No employee relations found in dropdown data. Please reload the page.'
                  .tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }
    String className = '';
    if (_selectedClassCode != null && _selectedClassCode! > 0) {
      try {
        final classList =
            medicalProvider.bindInfoEndData?.classDDL ??
            medicalProvider.classDDL;
        if (classList.isNotEmpty) {
          final classItem = classList.firstWhere(
            (item) => item.classCode == _selectedClassCode,
          );
          className = classItem.className;
        }
      } catch (e) {
        AppLogger.d(
          '⚠️ [MEMBER] Class not found for classCode: $_selectedClassCode',
        );
      }
    }
    String? birthDateG;
    String? birthDateH;
    final identityStr = _memberIdController.text.trim();
    final isHijriId = _isHijriIdentity(identityStr);
    final isGregorianId = _isGregorianIdentity(identityStr);
    final dobInput = _dobController.text.trim();
    if (dobInput.isNotEmpty) {
      try {
        if (isHijriId) {
          birthDateH =
              DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(dobInput) ??
              dobInput.replaceAll('/', '-');
          birthDateG = null;
        } else if (isGregorianId) {
          birthDateG = _normalizeGregorianForBackend(dobInput);
          birthDateH = null;
        } else {
          birthDateG = null;
          birthDateH = null;
        }
      } catch (e) {
        AppLogger.d('⚠️ [MEMBER] Error parsing DOB: $e');
        birthDateH = null;
        birthDateG = null;
      }
    } else {
      birthDateG = null;
      birthDateH = null;
    }
    final existingMember = medicalProvider.memberList.firstWhere(
      (member) => member.identityNo == identityNo,
      orElse: () => Member(),
    );
    final sponsorNo =
        _selectedMemberType == 'DEPENDENT'
            ? (_selectedEmployeeSponsorId ??
                (int.tryParse(_sponsorIdController.text.trim()) ?? 0))
            : (int.tryParse(medicalProvider.sponsorNo ?? '0') ?? 0);
    final hdfAnswers =
        medicalProvider.getHdfDDL().isNotEmpty
            ? medicalProvider
                .getHdfDDL()
                .map(
                  (q) => HdfAnswer(
                    identityNo: identityNo.toString(),
                    questionNo: q.questionNo ?? 0,
                    diagnosisDesc: null,
                    otherNotes: null,
                  ),
                )
                .toList()
            : <HdfAnswer>[];
    final member = Member(
      memberType: _selectedMemberType,
      idTypeCode: 1,
      identityNo: identityNo,
      sponsorNo: sponsorNo,
      idExpiry: existingMember.idExpiry,
      birthDateG: birthDateG,
      birthDateH: birthDateH,
      name: existingMember.name ?? 'Member ${_memberIdController.text}',
      className: className,
      classCode: _selectedClassCode ?? 0,
      relation: relationDescription,
      relationCode: relationCode,
      genderCode: existingMember.genderCode ?? 1,
      nationalityCode: existingMember.nationalityCode ?? 1,
      occupationCode: existingMember.occupationCode ?? 1,
      maritalStatusCode: _isMarried ? 1 : 0,
      mobileNo:
          _mobileController.text.isNotEmpty
              ? _mobileController.text
              : (existingMember.mobileNo ?? ''),
      buildingNo: existingMember.buildingNo ?? 0,
      street: existingMember.street ?? '',
      district: existingMember.district ?? '',
      cityCode: existingMember.cityCode ?? 0,
      zipCode: existingMember.zipCode ?? 0,
      unitNo: existingMember.unitNo ?? 0,
      additionalNo: existingMember.additionalNo ?? 0,
      weight: existingMember.weight ?? 0.0,
      height: existingMember.height ?? 0.0,
      isVerified: false,
      maritalStatus: _isMarried ? 'Married'.tr() : 'Single'.tr(),
      hdf: hdfAnswers,
    );
    final isDuplicate = medicalProvider.memberList.any(
      (m) => m.identityNo != null && m.identityNo == identityNo,
    );
    if (isDuplicate) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member already exists'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    medicalProvider.addMember(member);
    _memberIdController.clear();
    _sponsorIdController.clear();
    _mobileController.clear();
    _dobController.clear();
    setState(() {
      _isMarried = false;
      _selectedClassCode = null;
      _selectedRelationCode = null;
      _selectedEmployeeSponsorId = null;
      _hasAttemptedValidation = false;
    });
    Future.microtask(() {
      if (mounted) {
        _formKey.currentState?.reset();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Member added successfully. Please verify all members before proceeding.'
              .tr(),
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }
  List<String> _validateDependentMembers(
    List<Member> members,
    MedicalProvider medicalProvider,
  ) {
    final validationErrors = <String>[];
    AppLogger.d(
      '🔍 [VALIDATE_DEPENDENTS] Starting validation for ${members.length} members',
    );
    int dependentCount = 0;
    for (final member in members) {
      if (member.memberType?.toUpperCase() != 'DEPENDENT' &&
          member.memberType != 'DEPENDENT') {
        continue;
      }
      dependentCount++;
      final dependentIdentityNo = member.identityNo;
      final sponsorNo = member.sponsorNo;
      AppLogger.d(
        '🔍 [VALIDATE_DEPENDENTS] Validating dependent #$dependentCount: ID=$dependentIdentityNo, sponsorNo=$sponsorNo, classCode=${member.classCode}, className=${member.className}',
      );
      if (sponsorNo == null || sponsorNo == 0) {
        AppLogger.d(
          '❌ [VALIDATE_DEPENDENTS] Dependent $dependentIdentityNo has invalid sponsorNo: $sponsorNo',
        );
        validationErrors.add(
          'Dependent with Identity Number ${dependentIdentityNo ?? 'N/A'} has invalid Sponsor ID. Please select a valid employee as sponsor.'
              .tr(),
        );
        continue;
      }
      AppLogger.d(
        '✅ [VALIDATE_DEPENDENTS] Dependent #$dependentCount has valid sponsorNo: $sponsorNo (backend will validate employee existence)',
      );
    }
    AppLogger.d(
      '🔍 [VALIDATE_DEPENDENTS] Validation complete. Found ${validationErrors.length} error(s)',
    );
    if (validationErrors.isNotEmpty) {
      for (final error in validationErrors) {
        AppLogger.d('   Error: $error');
      }
    }
    return validationErrors;
  }
  Future<void> _verifyAllMembers(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) async {
    final unverifiedMembers =
        medicalProvider.memberList
            .where((member) => member.isVerified != true)
            .toList();
    if (unverifiedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('All members are already verified.'.tr()),
          backgroundColor: AppColors.info,
        ),
      );
      return;
    }
    final validationErrors = _validateDependentMembers(
      unverifiedMembers,
      medicalProvider,
    );
    if (validationErrors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Validation failed:'.tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              ...validationErrors.map(
                (error) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $error'),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 8),
        ),
      );
      return;
    }
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final regNo = authProvider.regNo ?? '';
    if (regNo.isEmpty ||
        _endorsementNo == null ||
        _endorsementNo!.isEmpty ||
        widget.policyNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Missing required information for verification'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Text('Verifying ${unverifiedMembers.length} member(s)...'.tr()),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    String? sponsorNoStr = medicalProvider.sponsorNo;
    if (sponsorNoStr == null || sponsorNoStr.isEmpty) {
      sponsorNoStr = medicalProvider.bindInfoEndData?.companyDetails?.sponsorNo;
      if (sponsorNoStr != null && sponsorNoStr.isNotEmpty) {
        AppLogger.d(
          '🔧 [VERIFY_ALL] Using sponsor number from bindInfoEndData: $sponsorNoStr',
        );
      }
    }
    final mainSponsorNo = int.tryParse(sponsorNoStr ?? '0') ?? 0;
    final employeeIdentityNos = <int>{};
    for (final member in medicalProvider.memberList) {
      if (member.memberType == 'EMPLOYEE' && member.identityNo != null) {
        employeeIdentityNos.add(member.identityNo!);
      }
    }
    final memberRequests =
        unverifiedMembers.map((member) {
          int correctedSponsorNo = member.sponsorNo ?? 0;
          if (member.memberType == 'EMPLOYEE') {
            if (correctedSponsorNo == 0 && mainSponsorNo > 0) {
              correctedSponsorNo = mainSponsorNo;
              AppLogger.d(
                '🔧 [VERIFY_ALL] Corrected EMPLOYEE ${member.identityNo} sponsorNo from 0 to $mainSponsorNo',
              );
            }
          } else if (member.memberType == 'DEPENDENT') {
            if (correctedSponsorNo == 0) {
              AppLogger.d(
                '⚠️ [VERIFY_ALL] DEPENDENT ${member.identityNo} has sponsorNo=0, validation should catch this',
              );
            } else {
              if (!employeeIdentityNos.contains(correctedSponsorNo)) {
                AppLogger.d(
                  '⚠️ [VERIFY_ALL] DEPENDENT ${member.identityNo} sponsorNo=$correctedSponsorNo does not match any employee identity number',
                );
              }
            }
          }
          List<request_models.HdfAnswer> hdfAnswers;
          if (member.hdf != null && member.hdf!.isNotEmpty) {
            hdfAnswers =
                member.hdf!.map((hdf) {
                  final identityNoInt =
                      hdf.identityNo != null
                          ? (int.tryParse(hdf.identityNo!) ??
                              member.identityNo ??
                              0)
                          : (member.identityNo ?? 0);
                  final questionNo = hdf.questionNo ?? 0;
                  final value =
                      (hdf.diagnosisDesc != null &&
                              hdf.diagnosisDesc!.isNotEmpty)
                          ? 'Y'
                          : 'N';
                  return request_models.HdfAnswer(
                    identityNo: identityNoInt,
                    code: questionNo,
                    value: value,
                  );
                }).toList();
          } else {
            final hdfDDL = medicalProvider.getHdfDDL();
            hdfAnswers =
                hdfDDL.isNotEmpty
                    ? hdfDDL
                        .map(
                          (q) => request_models.HdfAnswer(
                            identityNo: member.identityNo ?? 0,
                            code: q.questionNo ?? 0,
                            value: 'N',
                          ),
                        )
                        .toList()
                    : <request_models.HdfAnswer>[];
            AppLogger.d(
              '🔧 [VERIFY_ALL] Created ${hdfAnswers.length} default HDF answers (all "N") for member ${member.identityNo}',
            );
          }
          final identityNoStr = (member.identityNo ?? 0).toString();
          final isHijriId = _isHijriIdentity(identityNoStr);
          final isGregorianId = _isGregorianIdentity(identityNoStr);
          String birthDateG = member.birthDateG ?? '';
          String birthDateH = member.birthDateH ?? '';
          if (isHijriId) {
            birthDateH = _formatHijriInput(birthDateH);
          } else if (isGregorianId) {
            if (birthDateG.isNotEmpty) {
              birthDateG = _normalizeGregorianForBackend(
                birthDateG,
              ).replaceAll('-', '/');
            }
          }
          final request = MedicalMemberRequest(
            memberType: member.memberType ?? 'EMPLOYEE',
            idTypeCode: member.idTypeCode ?? 1,
            identityNo: member.identityNo ?? 0,
            sponsorNo: correctedSponsorNo,
            idExpiry: member.idExpiry ?? '',
            birthDateG: birthDateG,
            birthDateH: birthDateH,
            name: member.name ?? '',
            className: member.className ?? '',
            classCode: member.classCode ?? 0,
            relation: member.relation ?? '',
            relationCode: member.relationCode ?? 0,
            genderCode: member.genderCode ?? 1,
            nationalityCode: member.nationalityCode ?? 1,
            occupationCode: member.occupationCode ?? 1,
            maritalStatusCode: member.maritalStatusCode ?? 0,
            mobileNo: member.mobileNo ?? '',
            buildingNo: member.buildingNo ?? 0,
            street: member.street ?? '',
            district: member.district ?? '',
            cityCode: member.cityCode ?? 0,
            zipCode: member.zipCode ?? 0,
            unitNo: member.unitNo ?? 0,
            additionalNo: member.additionalNo ?? 0,
            weight: (member.weight ?? 0.0).toInt(),
            height: (member.height ?? 0.0).toInt(),
            isVerified: false,
            maritalStatus: member.maritalStatus ?? 'Single'.tr(),
            hdf: hdfAnswers,
          );
          AppLogger.d(
            '📤 [VERIFY_ALL] ========== SENDING MEMBER FOR VERIFICATION ==========',
          );
          AppLogger.d('   IdentityNo: ${request.identityNo}');
          AppLogger.d('   MemberType: ${request.memberType}');
          AppLogger.d('   Name: ${request.name}');
          AppLogger.d(
            '   SponsorNo: ${request.sponsorNo} (original: ${member.sponsorNo}, corrected: $correctedSponsorNo)',
          );
          AppLogger.d(
            '   Class: ${request.className} (code: ${request.classCode})',
          );
          AppLogger.d(
            '   Relation: ${request.relation} (code: ${request.relationCode})',
          );
          AppLogger.d('   GenderCode: ${request.genderCode}');
          AppLogger.d('   NationalityCode: ${request.nationalityCode}');
          AppLogger.d('   OccupationCode: ${request.occupationCode}');
          AppLogger.d(
            '   MaritalStatus: ${request.maritalStatus} (code: ${request.maritalStatusCode})',
          );
          AppLogger.d(
            '   DOB (Hijri): ${request.birthDateH}, (Gregorian): ${request.birthDateG}',
          );
          AppLogger.d(
            '   DOB Logic: Identity starts with ${identityNoStr.isNotEmpty ? identityNoStr[0] : "N/A"} - ${identityNoStr.startsWith('1')
                ? "Hijri only"
                : (identityNoStr.startsWith('2') || identityNoStr.startsWith('3'))
                ? "Gregorian only"
                : "Fallback"}',
          );
          AppLogger.d('   IdExpiry: ${request.idExpiry}');
          AppLogger.d('   MobileNo: ${request.mobileNo}');
          AppLogger.d(
            '   Address - BuildingNo: ${request.buildingNo}, Street: ${request.street}, District: ${request.district}',
          );
          AppLogger.d(
            '   Address - CityCode: ${request.cityCode}, ZipCode: ${request.zipCode}, AdditionalNo: ${request.additionalNo}',
          );
          AppLogger.d(
            '   Physical - Weight: ${request.weight}, Height: ${request.height}',
          );
          AppLogger.d('   HDF Answers: ${hdfAnswers.length ?? 0} answers');
          return request;
        }).toList();
    final verifySuccess = await medicalProvider.verifyMembersEndOnly(
      regNo,
      widget.policyNo!,
      _endorsementNo!,
      memberRequests,
    );
    if (!mounted) return;
    if (!verifySuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (medicalProvider.error?.trim().isEmpty ?? true)
                ? 'Failed to verify members'
                : medicalProvider.error!,
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    final verifiedCount =
        medicalProvider.memberList
            .where((member) => member.isVerified == true)
            .length;
    final stillUnverified =
        medicalProvider.memberList
            .where((member) => member.isVerified != true)
            .toList();
    if (stillUnverified.isNotEmpty) {
      final unverifiedIds = stillUnverified
          .map((m) => m.identityNo?.toString() ?? 'N/A')
          .join(', ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${stillUnverified.length} member(s) could not be verified: $unverifiedIds'
                    .tr(),
              ),
              const SizedBox(height: 8),
              Text(
                'Please edit these members and try again.'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 8),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully verified $verifiedCount member(s).'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
      _memberIdController.clear();
      _sponsorIdController.clear();
      _mobileController.clear();
      _dobController.clear();
      setState(() {
        _isMarried = false;
        _selectedClassCode = null;
        _selectedRelationCode = null;
        _selectedEmployeeSponsorId = null;
        _hasAttemptedValidation = false;
      });
      Future.microtask(() {
        if (mounted) {
          _formKey.currentState?.reset();
        }
      });
    }
    setState(() {});
  }
  void _showEditMemberBottomSheet(
    BuildContext context,
    Member member,
    int index,
    MedicalProvider medicalProvider,
  ) {
    final editFormKey = GlobalKey<FormState>();
    final editMemberIdController = TextEditingController(
      text: member.identityNo?.toString() ?? '',
    );
    final editSponsorIdController = TextEditingController(
      text: member.sponsorNo?.toString() ?? '',
    );
    String? mobileNumber = member.mobileNo;
    if ((mobileNumber == null || mobileNumber.isEmpty) &&
        member.identityNo != null) {
      final employeeList = medicalProvider.getEmployeeList();
      try {
        final matchingEmployee = employeeList.firstWhere(
          (employee) => employee.identityNo == member.identityNo,
        );
        if (matchingEmployee.mobileNumber != null &&
            matchingEmployee.mobileNumber!.isNotEmpty) {
          mobileNumber = matchingEmployee.mobileNumber;
          AppLogger.d(
            '✅ [EDIT_MEMBER] Retrieved mobile number $mobileNumber from employeeList for member ${member.identityNo}',
          );
        }
      } catch (e) {
        AppLogger.d(
          '⚠️ [EDIT_MEMBER] Member ${member.identityNo} not found in employeeList, using mobileNo from member: ${member.mobileNo}',
        );
      }
    }
    final editMobileController = TextEditingController(
      text: mobileNumber ?? '',
    );
    final initialIdentity = editMemberIdController.text.trim();
    bool editIsHijri = _isHijriIdentity(initialIdentity);
    bool editIsGregorian = _isGregorianIdentity(initialIdentity);
    final editDobController = TextEditingController(
      text:
          editIsHijri
              ? _formatHijriInput(member.birthDateH)
              : (editIsGregorian
                  ? _formatGregorianInput(member.birthDateG)
                  : ''),
    );
    String editMemberType = member.memberType ?? 'EMPLOYEE';
    int? editSelectedClassCode = member.classCode;
    int? editSelectedRelationCode = member.relationCode;
    int? editSelectedEmployeeSponsorId;
    bool editIsMarried = member.maritalStatusCode == 1;
    bool editIsDobFieldVisible = editIsHijri;
    if (editMemberType == 'DEPENDENT' && member.sponsorNo != null) {
      final employees =
          medicalProvider.memberList
              .where((m) => m.memberType == 'EMPLOYEE' && m.identityNo != null)
              .toList();
      if (employees.isNotEmpty) {
        final matchingEmployee = employees.firstWhere(
          (e) => e.identityNo == member.sponsorNo,
          orElse: () => Member(),
        );
        if (matchingEmployee.identityNo != null) {
          editSelectedEmployeeSponsorId = member.sponsorNo;
        } else {
          editSelectedEmployeeSponsorId = null;
        }
      } else {
        editSelectedEmployeeSponsorId = null;
      }
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setModalState) => Container(
                  height: MediaQuery.of(context).size.height * 0.9,
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Edit Member'.tr(),
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Form(
                            key: editFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Member Type'.tr(),
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                SegmentedButton<String>(
                                  segments: [
                                    ButtonSegment(
                                      value: 'EMPLOYEE',
                                      label: Text('Employee'.tr()),
                                    ),
                                    ButtonSegment(
                                      value: 'DEPENDENT',
                                      label: Text('Dependent'.tr()),
                                    ),
                                  ],
                                  selected: {editMemberType},
                                  onSelectionChanged: (
                                    Set<String> newSelection,
                                  ) {
                                    setModalState(() {
                                      editMemberType = newSelection.first;
                                      editSelectedRelationCode = null;
                                      editSelectedEmployeeSponsorId = null;
                                    });
                                  },
                                ),
                                const SizedBox(height: 24),
                                TextFormField(
                                  controller: editMemberIdController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 10,
                                  onChanged: (value) {
                                    final trimmedValue = value.trim();
                                    editIsHijri = _isHijriIdentity(
                                      trimmedValue,
                                    );
                                    editIsGregorian = _isGregorianIdentity(
                                      trimmedValue,
                                    );
                                    final shouldShowDob = editIsHijri;
                                    setModalState(() {
                                      editIsDobFieldVisible = shouldShowDob;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter member ID'.tr();
                                    }
                                    final trimmedValue = value.trim();
                                    if (!RegExp(
                                      r'^\d+$',
                                    ).hasMatch(trimmedValue)) {
                                      return 'Member ID must contain only digits'
                                          .tr();
                                    }
                                    if (trimmedValue.length != 10) {
                                      return 'Member ID must be exactly 10 digits'
                                          .tr();
                                    }
                                    if (!trimmedValue.startsWith('1') &&
                                        !trimmedValue.startsWith('2') &&
                                        !trimmedValue.startsWith('3') &&
                                        !trimmedValue.startsWith('4')) {
                                      return 'Member ID must start with 1, 2, 3, or 4'
                                          .tr();
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Member ID'.tr(),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    prefixIcon: const Icon(Icons.badge),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (editIsDobFieldVisible) ...[
                                  TextFormField(
                                    controller: editDobController,
                                    decoration: InputDecoration(
                                      labelText:
                                          'Date of Birth (Hijri - DD/MM/YYYY)'
                                              .tr(),
                                      hintText: 'DD/MM/YYYY (Hijri)'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.calendar_today,
                                      ),
                                    ),
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9/]'),
                                      ),
                                    ],
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter date of birth'
                                            .tr();
                                      }
                                      final error = Validators.validateDdMmYyyy(
                                        value,
                                        isHijri: true,
                                      );
                                      if (error != null) {
                                        return error;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                if (editMemberType == 'DEPENDENT') ...[
                                  MedicalBottomSheetDropdown<RelationItem>(
                                    items: medicalProvider.getRelationDDLByType(
                                      'DEPENDENT',
                                    ),
                                    selectedValue:
                                        editSelectedRelationCode?.toString(),
                                    label: 'Relation'.tr(),
                                    hint: 'Select relation'.tr(),
                                    getCode: (item) => item.code.toString(),
                                    getDisplayText:
                                        (item, language) =>
                                            language == 'ar' &&
                                                    item.descAr != null
                                                ? item.descAr!
                                                : item.descEn,
                                    onChanged: (value) {
                                      if (value != null) {
                                        final code = int.tryParse(value);
                                        if (code != null) {
                                          setModalState(() {
                                            editSelectedRelationCode = code;
                                          });
                                        }
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  Builder(
                                    builder: (context) {
                                      final employees =
                                          medicalProvider.memberList
                                              .where(
                                                (m) =>
                                                    m.memberType ==
                                                        'EMPLOYEE' &&
                                                    m.identityNo != null,
                                              )
                                              .toList();
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (employees.isNotEmpty) ...[
                                            MedicalBottomSheetDropdown<Member>(
                                              items: employees,
                                              selectedValue:
                                                  editSelectedEmployeeSponsorId
                                                      ?.toString(),
                                              label:
                                                  'Sponsor ID (Select Employee)'
                                                      .tr(),
                                              hint:
                                                  'Select employee or enter below'
                                                      .tr(),
                                              getCode:
                                                  (member) =>
                                                      member.identityNo
                                                          ?.toString() ??
                                                      '',
                                              getDisplayText: (
                                                member,
                                                language,
                                              ) {
                                                final name =
                                                    member.name ?? 'N/A';
                                                final id =
                                                    member.identityNo
                                                        ?.toString() ??
                                                    '';
                                                return '$id - $name';
                                              },
                                              onChanged: (value) {
                                                if (value != null) {
                                                  final identityNo =
                                                      int.tryParse(value);
                                                  if (identityNo != null) {
                                                    setModalState(() {
                                                      editSelectedEmployeeSponsorId =
                                                          identityNo;
                                                      editSponsorIdController
                                                          .clear();
                                                    });
                                                  }
                                                } else {
                                                  setModalState(() {
                                                    editSelectedEmployeeSponsorId =
                                                        null;
                                                  });
                                                }
                                              },
                                            ),
                                            const SizedBox(height: 16),
                                          ],
                                          TextFormField(
                                            controller: editSponsorIdController,
                                            decoration: InputDecoration(
                                              labelText: 'Sponsor ID'.tr(),
                                              hintText:
                                                  employees.isNotEmpty
                                                      ? 'Or enter Sponsor ID manually'
                                                          .tr()
                                                      : 'Enter Sponsor ID'.tr(),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              prefixIcon: const Icon(
                                                Icons.badge,
                                              ),
                                            ),
                                            keyboardType: TextInputType.number,
                                            maxLength: 10,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            onChanged: (value) {
                                              if (value.trim().isNotEmpty) {
                                                setModalState(() {
                                                  editSelectedEmployeeSponsorId =
                                                      null;
                                                });
                                              }
                                            },
                                            validator: (value) {
                                              if (editSelectedEmployeeSponsorId ==
                                                      null &&
                                                  (value == null ||
                                                      value.trim().isEmpty)) {
                                                return 'Please select an employee or enter Sponsor ID'
                                                    .tr();
                                              }
                                              if (value != null &&
                                                  value.trim().isNotEmpty) {
                                                return Validators.validateDigits(
                                                  value,
                                                  maxLen: 10,
                                                  fieldName: 'Sponsor ID',
                                                );
                                              }
                                              return null;
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                MedicalBottomSheetDropdown<ClassItem>(
                                  items:
                                      medicalProvider
                                          .bindInfoEndData
                                          ?.classDDL ??
                                      medicalProvider.classDDL,
                                  selectedValue:
                                      editSelectedClassCode?.toString(),
                                  label: 'Insurance Class'.tr(),
                                  hint: 'Select class'.tr(),
                                  getCode: (item) => item.classCode.toString(),
                                  getDisplayText:
                                      (item, language) => item.displayName,
                                  onChanged: (value) {
                                    if (value != null) {
                                      final code = int.tryParse(value);
                                      if (code != null) {
                                        setModalState(() {
                                          editSelectedClassCode = code;
                                        });
                                      }
                                    }
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: editMobileController,
                                  decoration: InputDecoration(
                                    labelText: 'Mobile Number'.tr(),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    prefixIcon: const Icon(Icons.phone),
                                  ),
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter mobile number'.tr();
                                    }
                                    final trimmedValue = value.trim();
                                    if (!RegExp(
                                      r'^\d+$',
                                    ).hasMatch(trimmedValue)) {
                                      return 'Mobile number must contain only digits'
                                          .tr();
                                    }
                                    if (trimmedValue.length != 10) {
                                      return 'Mobile number must be exactly 10 digits'
                                          .tr();
                                    }
                                    if (!trimmedValue.startsWith('05')) {
                                      return 'Mobile number must start with 05'
                                          .tr();
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                CheckboxListTile(
                                  title: Text('Married'.tr()),
                                  value: editIsMarried,
                                  onChanged: (value) {
                                    setModalState(() {
                                      editIsMarried = value ?? false;
                                    });
                                  },
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed:
                                        medicalProvider.isLoading
                                            ? null
                                            : () async {
                                              if (!editFormKey.currentState!
                                                  .validate()) {
                                                return;
                                              }
                                              final newIdentityNoStr =
                                                  editMemberIdController.text
                                                      .trim();
                                              if (newIdentityNoStr.isEmpty) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Please enter member ID'
                                                          .tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                                return;
                                              }
                                              final newIdentityNo =
                                                  int.tryParse(
                                                    newIdentityNoStr,
                                                  );
                                              if (newIdentityNo == null ||
                                                  newIdentityNo == 0) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Invalid member ID'.tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                                return;
                                              }
                                              if (editSelectedClassCode ==
                                                      null ||
                                                  editSelectedClassCode == 0) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Please select insurance class'
                                                          .tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                                return;
                                              }
                                              if (editMemberType ==
                                                      'DEPENDENT' &&
                                                  editSelectedRelationCode ==
                                                      null) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Please select relation'
                                                          .tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                                return;
                                              }
                                              if (editMemberType ==
                                                  'DEPENDENT') {
                                                if (editSelectedEmployeeSponsorId ==
                                                        null &&
                                                    editSponsorIdController.text
                                                        .trim()
                                                        .isEmpty) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Please select an employee or enter Sponsor ID'
                                                            .tr(),
                                                      ),
                                                      backgroundColor:
                                                          AppColors.error,
                                                    ),
                                                  );
                                                  return;
                                                }
                                                if (editSelectedEmployeeSponsorId ==
                                                        null &&
                                                    editSponsorIdController.text
                                                        .trim()
                                                        .isNotEmpty) {
                                                  final validationError =
                                                      Validators.validateDigits(
                                                        editSponsorIdController
                                                            .text
                                                            .trim(),
                                                        maxLen: 10,
                                                        fieldName: 'Sponsor ID',
                                                      );
                                                  if (validationError != null) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          validationError,
                                                        ),
                                                        backgroundColor:
                                                            AppColors.error,
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                }
                                              }
                                              String className = '';
                                              try {
                                                final classList =
                                                    medicalProvider
                                                        .bindInfoEndData
                                                        ?.classDDL ??
                                                    medicalProvider.classDDL;
                                                final classItem = classList
                                                    .firstWhere(
                                                      (item) =>
                                                          item.classCode ==
                                                          editSelectedClassCode,
                                                    );
                                                className = classItem.className;
                                              } catch (e) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Invalid class selected'
                                                          .tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                                return;
                                              }
                                              String relationDescription = '';
                                              int relationCode = 1;
                                              if (editMemberType ==
                                                  'DEPENDENT') {
                                                try {
                                                  final relationItem =
                                                      medicalProvider
                                                          .getRelationDDLByType(
                                                            'DEPENDENT',
                                                          )
                                                          .firstWhere(
                                                            (item) =>
                                                                item.code ==
                                                                editSelectedRelationCode,
                                                          );
                                                  relationDescription =
                                                      relationItem.descEn;
                                                  relationCode =
                                                      relationItem.code;
                                                } catch (e) {
                                                  relationDescription =
                                                      'DEPENDENT';
                                                }
                                              } else {
                                                final allRelations =
                                                    medicalProvider
                                                        .getRelationDDL();
                                                AppLogger.d(
                                                  '🔍 [EDIT_MEMBER] Total relations in DDL: ${allRelations.length}',
                                                );
                                                AppLogger.d(
                                                  '🔍 [EDIT_MEMBER] Relation memberTypes: ${allRelations.map((r) => '${r.code}:${r.memberType}').toList()}',
                                                );
                                                final employeeRelations =
                                                    allRelations
                                                        .where(
                                                          (item) =>
                                                              item.memberType
                                                                  .trim()
                                                                  .toUpperCase() ==
                                                              'EMPLOYEE',
                                                        )
                                                        .toList();
                                                AppLogger.d(
                                                  '🔍 [EDIT_MEMBER] Filtered EMPLOYEE relations: ${employeeRelations.length}',
                                                );
                                                if (employeeRelations
                                                    .isNotEmpty) {
                                                  AppLogger.d(
                                                    '🔍 [EDIT_MEMBER] EMPLOYEE relations found: ${employeeRelations.map((r) => '${r.code}:${r.descEn}').toList()}',
                                                  );
                                                } else {
                                                  AppLogger.d(
                                                    '❌ [EDIT_MEMBER] No EMPLOYEE relations found after filtering',
                                                  );
                                                }
                                                if (employeeRelations
                                                    .isNotEmpty) {
                                                  try {
                                                    final principalRelation =
                                                        employeeRelations
                                                            .firstWhere(
                                                              (item) =>
                                                                  item.code ==
                                                                  1,
                                                            );
                                                    relationCode =
                                                        principalRelation.code;
                                                    relationDescription =
                                                        principalRelation
                                                            .descEn;
                                                  } catch (e) {
                                                    try {
                                                      final principalRelation =
                                                          employeeRelations
                                                              .firstWhere(
                                                                (item) =>
                                                                    item.descEn
                                                                        .toUpperCase() ==
                                                                    'PRINCIPAL',
                                                              );
                                                      relationCode =
                                                          principalRelation
                                                              .code;
                                                      relationDescription =
                                                          principalRelation
                                                              .descEn;
                                                    } catch (e2) {
                                                      final firstRelation =
                                                          employeeRelations
                                                              .first;
                                                      relationCode =
                                                          firstRelation.code;
                                                      relationDescription =
                                                          firstRelation.descEn;
                                                    }
                                                  }
                                                } else {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'No employee relations found in dropdown data. Please reload the page.'
                                                            .tr(),
                                                      ),
                                                      backgroundColor:
                                                          AppColors.error,
                                                    ),
                                                  );
                                                  return;
                                                }
                                              }
                                              final newIdentityNoStrNormalized =
                                                  newIdentityNoStr;
                                              final newIsHijri =
                                                  _isHijriIdentity(
                                                    newIdentityNoStrNormalized,
                                                  );
                                              final newIsGregorian =
                                                  _isGregorianIdentity(
                                                    newIdentityNoStrNormalized,
                                                  );
                                              String? birthDateG =
                                                  member.birthDateG;
                                              String? birthDateH =
                                                  member.birthDateH;
                                              if (editDobController
                                                  .text
                                                  .isNotEmpty) {
                                                if (newIsHijri) {
                                                  birthDateH =
                                                      DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(
                                                        editDobController.text
                                                            .trim(),
                                                      ) ??
                                                      editDobController.text
                                                          .trim()
                                                          .replaceAll('/', '-');
                                                } else if (newIsGregorian) {
                                                  birthDateG =
                                                      _normalizeGregorianForBackend(
                                                        editDobController.text
                                                            .trim(),
                                                      );
                                                }
                                              }
                                              final oldIdentityNo =
                                                  member.identityNo;
                                              final updatedMember = Member(
                                                memberType: editMemberType,
                                                idTypeCode:
                                                    member.idTypeCode ?? 1,
                                                identityNo: newIdentityNo,
                                                sponsorNo:
                                                    editMemberType ==
                                                            'DEPENDENT'
                                                        ? (editSelectedEmployeeSponsorId ??
                                                            (int.tryParse(
                                                                  editSponsorIdController
                                                                      .text
                                                                      .trim(),
                                                                ) ??
                                                                0))
                                                        : (int.tryParse(
                                                              medicalProvider
                                                                      .sponsorNo ??
                                                                  '0',
                                                            ) ??
                                                            0),
                                                idExpiry: member.idExpiry,
                                                birthDateG: birthDateG,
                                                birthDateH: birthDateH,
                                                name: member.name,
                                                className: className,
                                                classCode:
                                                    editSelectedClassCode,
                                                relation: relationDescription,
                                                relationCode: relationCode,
                                                genderCode:
                                                    member.genderCode ?? 1,
                                                nationalityCode:
                                                    member.nationalityCode ?? 1,
                                                occupationCode:
                                                    member.occupationCode ?? 1,
                                                maritalStatusCode:
                                                    editIsMarried ? 1 : 0,
                                                mobileNo:
                                                    editMobileController
                                                            .text
                                                            .isNotEmpty
                                                        ? editMobileController
                                                            .text
                                                        : member.mobileNo,
                                                buildingNo:
                                                    member.buildingNo ?? 0,
                                                street: member.street,
                                                district: member.district,
                                                cityCode: member.cityCode ?? 0,
                                                zipCode: member.zipCode ?? 0,
                                                unitNo: member.unitNo ?? 0,
                                                additionalNo:
                                                    member.additionalNo ?? 0,
                                                weight: member.weight ?? 0.0,
                                                height: member.height ?? 0.0,
                                                isVerified: false,
                                                maritalStatus:
                                                    editIsMarried
                                                        ? 'Married'.tr()
                                                        : 'Single'.tr(),
                                                hdf: member.hdf,
                                              );
                                              if (updatedMember.identityNo !=
                                                      null &&
                                                  oldIdentityNo != null) {
                                                medicalProvider
                                                    .updateMemberByIdentityNo(
                                                      oldIdentityNo,
                                                      updatedMember,
                                                    );
                                              } else {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Error updating member: missing identity number'
                                                          .tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                                return;
                                              }
                                              Navigator.of(context).pop();
                                              if (member.isVerified == true) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Row(
                                                      children: [
                                                        const SizedBox(
                                                          width: 20,
                                                          height: 20,
                                                          child: CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            valueColor:
                                                                AlwaysStoppedAnimation<
                                                                  Color
                                                                >(Colors.white),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 16,
                                                        ),
                                                        Text(
                                                          'Verifying updated member...'
                                                              .tr(),
                                                        ),
                                                      ],
                                                    ),
                                                    duration: const Duration(
                                                      seconds: 2,
                                                    ),
                                                  ),
                                                );
                                                final hdfAnswers =
                                                    updatedMember.hdf?.map((
                                                      hdf,
                                                    ) {
                                                      final identityNoInt =
                                                          hdf.identityNo != null
                                                              ? (int.tryParse(
                                                                    hdf.identityNo!,
                                                                  ) ??
                                                                  updatedMember
                                                                      .identityNo ??
                                                                  0)
                                                              : (updatedMember
                                                                      .identityNo ??
                                                                  0);
                                                      final questionNo =
                                                          hdf.questionNo ?? 0;
                                                      final value =
                                                          (hdf.diagnosisDesc !=
                                                                      null &&
                                                                  hdf
                                                                      .diagnosisDesc!
                                                                      .isNotEmpty)
                                                              ? 'Y'
                                                              : 'N';
                                                      return request_models.HdfAnswer(
                                                        identityNo:
                                                            identityNoInt,
                                                        code: questionNo,
                                                        value: value,
                                                      );
                                                    }).toList();
                                                final memberRequest =
                                                    MedicalMemberRequest(
                                                      memberType:
                                                          updatedMember
                                                              .memberType ??
                                                          'EMPLOYEE',
                                                      idTypeCode:
                                                          updatedMember
                                                              .idTypeCode ??
                                                          1,
                                                      identityNo:
                                                          updatedMember
                                                              .identityNo ??
                                                          0,
                                                      sponsorNo:
                                                          updatedMember
                                                              .sponsorNo ??
                                                          0,
                                                      idExpiry:
                                                          updatedMember
                                                              .idExpiry ??
                                                          '',
                                                      birthDateG:
                                                          updatedMember
                                                              .birthDateG ??
                                                          '',
                                                      birthDateH:
                                                          updatedMember
                                                              .birthDateH ??
                                                          '',
                                                      name:
                                                          updatedMember.name ??
                                                          '',
                                                      className:
                                                          updatedMember
                                                              .className ??
                                                          '',
                                                      classCode:
                                                          updatedMember
                                                              .classCode ??
                                                          0,
                                                      relation:
                                                          updatedMember
                                                              .relation ??
                                                          '',
                                                      relationCode:
                                                          updatedMember
                                                              .relationCode ??
                                                          0,
                                                      genderCode:
                                                          updatedMember
                                                              .genderCode ??
                                                          1,
                                                      nationalityCode:
                                                          updatedMember
                                                              .nationalityCode ??
                                                          1,
                                                      occupationCode:
                                                          updatedMember
                                                              .occupationCode ??
                                                          1,
                                                      maritalStatusCode:
                                                          updatedMember
                                                              .maritalStatusCode ??
                                                          0,
                                                      mobileNo:
                                                          updatedMember
                                                              .mobileNo ??
                                                          '',
                                                      buildingNo:
                                                          updatedMember
                                                              .buildingNo ??
                                                          0,
                                                      street:
                                                          updatedMember
                                                              .street ??
                                                          '',
                                                      district:
                                                          updatedMember
                                                              .district ??
                                                          '',
                                                      cityCode:
                                                          updatedMember
                                                              .cityCode ??
                                                          0,
                                                      zipCode:
                                                          updatedMember
                                                              .zipCode ??
                                                          0,
                                                      unitNo:
                                                          updatedMember
                                                              .unitNo ??
                                                          0,
                                                      additionalNo:
                                                          updatedMember
                                                              .additionalNo ??
                                                          0,
                                                      weight:
                                                          (updatedMember
                                                                      .weight ??
                                                                  0.0)
                                                              .toInt(),
                                                      height:
                                                          (updatedMember
                                                                      .height ??
                                                                  0.0)
                                                              .toInt(),
                                                      isVerified: false,
                                                      maritalStatus:
                                                          updatedMember
                                                              .maritalStatus ??
                                                          'Single'.tr(),
                                                      hdf: hdfAnswers,
                                                    );
                                                final authProvider =
                                                    Provider.of<AuthProvider>(
                                                      context,
                                                      listen: false,
                                                    );
                                                final regNo =
                                                    authProvider.regNo ?? '';
                                                if (regNo.isEmpty ||
                                                    _endorsementNo == null ||
                                                    widget.policyNo == null) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Missing required information for verification'
                                                            .tr(),
                                                      ),
                                                      backgroundColor:
                                                          AppColors.error,
                                                    ),
                                                  );
                                                  setState(() {});
                                                  return;
                                                }
                                                final verifySuccess =
                                                    await medicalProvider
                                                        .verifyMembersEndOnly(
                                                          regNo,
                                                          widget.policyNo!,
                                                          _endorsementNo!,
                                                          [memberRequest],
                                                        );
                                                if (verifySuccess) {
                                                  final updatedMemberFromList =
                                                      medicalProvider.memberList
                                                          .firstWhere(
                                                            (m) =>
                                                                m.identityNo ==
                                                                updatedMember
                                                                    .identityNo,
                                                            orElse:
                                                                () =>
                                                                    updatedMember,
                                                          );
                                                  if (updatedMemberFromList
                                                          .isVerified ==
                                                      true) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Member updated and verified successfully.'
                                                              .tr(),
                                                        ),
                                                        backgroundColor:
                                                            AppColors.success,
                                                      ),
                                                    );
                                                  } else {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Member updated successfully, but could not be verified. Please check the details.'
                                                              .tr(),
                                                        ),
                                                        backgroundColor:
                                                            AppColors.warning,
                                                      ),
                                                    );
                                                  }
                                                } else {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        (medicalProvider.error
                                                                    ?.trim()
                                                                    .isEmpty ??
                                                                true)
                                                            ? 'Member updated, but could not be verified. Please check the details.'
                                                                .tr()
                                                            : medicalProvider
                                                                .error!,
                                                      ),
                                                      backgroundColor:
                                                          AppColors.error,
                                                    ),
                                                  );
                                                }
                                              } else {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Member updated successfully.'
                                                          .tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.success,
                                                  ),
                                                );
                                              }
                                              setState(() {});
                                            },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text('Save'.tr()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          ),
    );
  }
  void _showHealthDeclarationDialog(
    BuildContext context,
    MedicalProvider medicalProvider,
    LanguageProvider languageProvider,
  ) {
    final isArabic = languageProvider.locale.languageCode == 'ar';
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Health Declaration'.tr(),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Do you need health declaration?'.tr(),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel'.tr(),
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToQuotation(context, medicalProvider, false);
              },
              child: Text(
                'No'.tr(),
                style: TextStyle(color: AppColors.warning),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToQuotation(context, medicalProvider, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Yes'.tr()),
            ),
          ],
        );
      },
    );
  }
  Future<void> _navigateToQuotation(
    BuildContext context,
    MedicalProvider medicalProvider,
    bool needsHealthDeclaration,
  ) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final regNo = authProvider.regNo ?? '';
    if (regNo.isEmpty || _endorsementNo == null || _endorsementNo!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Missing required information'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    if (!needsHealthDeclaration) {
      AppLogger.d(
        '🔍 [NAVIGATE_QUOTATION] No HDF selected - calling MemberHdfSaveEnd with Decision: NO...',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Text('Saving health declaration...'.tr()),
              ],
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      final membersHdfList =
          medicalProvider.memberList.map((member) {
            return MemberHdfEnd(
              identityNo: (member.identityNo ?? 0).toString(),
              questionNo: 0,
              diagnosisDesc: "string",
              otherNotes: "string",
            );
          }).toList();
      final hdfSaveSuccess = await medicalProvider.memberHdfSaveEndOnly(
        regNo,
        widget.policyNo!,
        _endorsementNo!,
        membersHdfList,
        "0",
        "0",
        "NO",
      );
      if (!mounted) return;
      if (!hdfSaveSuccess) {
        AppLogger.d(
          '❌ [NAVIGATE_QUOTATION] Failed to save HDF: ${medicalProvider.error}',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medicalProvider.error ?? 'Failed to save health declaration',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      AppLogger.d(
        '✅ [NAVIGATE_QUOTATION] HDF saved successfully, checking HDF case...',
      );
      final checkHdfSuccess = await medicalProvider.checkHdfCaseOnly(
        widget.policyNo!,
        _endorsementNo!,
      );
      if (!mounted) return;
      if (!checkHdfSuccess) {
        AppLogger.d(
          '❌ [NAVIGATE_QUOTATION] Failed to check HDF case: ${medicalProvider.error}',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(medicalProvider.error ?? 'HDF case check failed'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      AppLogger.d(
        '✅ [NAVIGATE_QUOTATION] HDF case checked successfully, loading premium details...',
      );
      final premiumSuccess = await medicalProvider.premiumDetailsEndOnly(
        widget.policyNo!,
        _endorsementNo!,
      );
      if (!mounted) return;
      if (!premiumSuccess) {
        AppLogger.d(
          '❌ [NAVIGATE_QUOTATION] Failed to load premium details: ${medicalProvider.error}',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medicalProvider.error ?? 'Failed to get premium details',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      AppLogger.d(
        '✅ [NAVIGATE_QUOTATION] Premium details loaded successfully, navigating to quotation screen',
      );
      NavigationHelper.safeGo(
        '/endorsements/member-addition-quotation?policyNo=${widget.policyNo}&endorsementNo=$_endorsementNo',
        context: context,
        isMounted: () => mounted,
      );
    } else {
      AppLogger.d(
        '🔍 [NAVIGATE_QUOTATION] HDF selected - navigating to health declaration screen',
      );
      AppLogger.d(
        '   📋 [NAVIGATE_QUOTATION] HDF screen will use verified members from medicalProvider.memberList',
      );
      AppLogger.d(
        '   ✅ [NAVIGATE_QUOTATION] All member data in _memberList comes from verified API response',
      );
      NavigationHelper.safePush(
        '/medical-health-declaration?policyNo=${widget.policyNo}&endorsementNo=$_endorsementNo&isEndorsement=true',
        context: context,
        isMounted: () => mounted,
      );
    }
  }
  Future<void> _handleNext() async {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (medicalProvider.memberList.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please add at least one member before proceeding.'.tr(),
            ),
            backgroundColor: AppColors.warning,
          ),
        );
      }
      return;
    }
    final unverifiedMembers =
        medicalProvider.memberList.where((m) => m.isVerified != true).toList();
    if (unverifiedMembers.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please verify all ${unverifiedMembers.length} member(s) before proceeding.',
            ),
            backgroundColor: AppColors.warning,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }
    final hasFormData =
        _memberIdController.text.isNotEmpty ||
        _mobileController.text.isNotEmpty ||
        _dobController.text.isNotEmpty ||
        _selectedClassCode != null ||
        _selectedRelationCode != null;
    if (hasFormData) {
      final memberIdText = _memberIdController.text.trim();
      if (memberIdText.isNotEmpty) {
        final memberId = int.tryParse(memberIdText);
        if (memberId != null) {
          final existingMember = medicalProvider.memberList.firstWhere(
            (m) => m.identityNo == memberId,
            orElse: () => Member(identityNo: -1),
          );
          if (existingMember.identityNo != -1) {
            _memberIdController.clear();
            _sponsorIdController.clear();
            _mobileController.clear();
            _dobController.clear();
            setState(() {
              _selectedClassCode = null;
              _selectedRelationCode = null;
              _selectedEmployeeSponsorId = null;
              _isMarried = false;
              _hasAttemptedValidation = false;
            });
            Future.microtask(() {
              if (mounted) {
                _formKey.currentState?.reset();
              }
            });
          } else {
            _memberIdController.clear();
            _sponsorIdController.clear();
            _mobileController.clear();
            _dobController.clear();
            setState(() {
              _selectedClassCode = null;
              _selectedRelationCode = null;
              _selectedEmployeeSponsorId = null;
              _isMarried = false;
              _hasAttemptedValidation = false;
            });
            Future.microtask(() {
              if (mounted) {
                _formKey.currentState?.reset();
              }
            });
          }
        } else {
          _memberIdController.clear();
          _sponsorIdController.clear();
          _mobileController.clear();
          _dobController.clear();
          setState(() {
            _selectedClassCode = null;
            _selectedRelationCode = null;
            _selectedEmployeeSponsorId = null;
            _isMarried = false;
            _hasAttemptedValidation = false;
          });
          Future.microtask(() {
            if (mounted) {
              _formKey.currentState?.reset();
            }
          });
        }
      } else {
        _memberIdController.clear();
        _sponsorIdController.clear();
        _mobileController.clear();
        _dobController.clear();
        setState(() {
          _selectedClassCode = null;
          _selectedRelationCode = null;
          _selectedEmployeeSponsorId = null;
          _isMarried = false;
          _hasAttemptedValidation = false;
        });
        Future.microtask(() {
          if (mounted) {
            _formKey.currentState?.reset();
          }
        });
      }
    }
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final regNo = authProvider.regNo ?? '';
    if (regNo.isEmpty || _endorsementNo == null || _endorsementNo!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Missing required information'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 16),
              Text('Saving members...'.tr()),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    final saveSuccess = await medicalProvider.saveMembersEndOnly(
      regNo,
      widget.policyNo!,
      _endorsementNo!,
    );
    if (!mounted) return;
    if (!saveSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(medicalProvider.error ?? 'Failed to save members'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    _showHealthDeclarationDialog(context, medicalProvider, languageProvider);
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, MedicalProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        medicalProvider,
        child,
      ) {
        final isArabic = languageProvider.locale.languageCode == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                NavigationHelper.safePop(context, fallbackRoute: '/policies');
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed:
                      () => NavigationHelper.safePop(
                        context,
                        fallbackRoute: '/policies',
                      ),
                ),
                title: Text('Member Addition'.tr()),
                actions: [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child:
                    _isLoadingPolicy
                        ? const Center(child: CircularProgressIndicator())
                        : _policyError != null
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 64,
                                color: AppColors.error,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _policyError!,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(color: AppColors.error),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () => _loadPolicyDetails(),
                                child: Text('Try Again'.tr()),
                              ),
                            ],
                          ),
                        )
                        : _isAlreadySubmittedForUW
                        ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 64,
                                  color: AppColors.error,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Endorsement Already Submitted and Sent for UW Approval'
                                      .tr(),
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed:
                                      () => NavigationHelper.safePop(context),
                                  child: Text('Go Back'.tr()),
                                ),
                              ],
                            ),
                          ),
                        )
                        : Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      RtlHelper.getCrossAxisAlignment(context),
                                  children: [
                                    Consumer<EndorsementsProvider>(
                                      builder: (
                                        context,
                                        endorsementsProvider,
                                        child,
                                      ) {
                                        return _buildPolicyDetailsSection(
                                          endorsementsProvider,
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    _buildSectionHeader(
                                      'Member Details'.tr(),
                                      Icons.people,
                                    ),
                                    const SizedBox(height: 24),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Scrollable.ensureVisible(
                                            _formKey.currentContext ?? context,
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                        icon: const Icon(Icons.add),
                                        label: Text('Member Addition'.tr()),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    _buildMemberTypeSelection(medicalProvider),
                                    const SizedBox(height: 24),
                                    _buildAddMemberForm(medicalProvider),
                                    const SizedBox(height: 24),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Added Members (${medicalProvider.memberList.length})'
                                              .tr(),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed:
                                              medicalProvider.isLoading
                                                  ? null
                                                  : () async {
                                                    if (medicalProvider
                                                        .memberList
                                                        .isEmpty) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'No members to remove'
                                                                .tr(),
                                                          ),
                                                          backgroundColor:
                                                              AppColors.warning,
                                                        ),
                                                      );
                                                      return;
                                                    }
                                                    final authProvider =
                                                        Provider.of<
                                                          AuthProvider
                                                        >(
                                                          context,
                                                          listen: false,
                                                        );
                                                    final regNo =
                                                        authProvider.regNo ??
                                                        '';
                                                    if (regNo.isEmpty ||
                                                        _endorsementNo ==
                                                            null ||
                                                        widget.policyNo ==
                                                            null) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Missing required information to remove members'
                                                                .tr(),
                                                          ),
                                                          backgroundColor:
                                                              AppColors.error,
                                                        ),
                                                      );
                                                      return;
                                                    }
                                                    final success =
                                                        await medicalProvider
                                                            .removeAllMembersWithApi(
                                                              regNo: regNo,
                                                              policyNo:
                                                                  widget
                                                                      .policyNo!,
                                                              endorsementNo:
                                                                  _endorsementNo!,
                                                            );
                                                    if (!mounted) return;
                                                    if (success) {
                                                      setState(() {
                                                        _hasAttemptedValidation =
                                                            true;
                                                      });
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'All members removed successfully'
                                                                .tr(),
                                                          ),
                                                          backgroundColor:
                                                              AppColors.success,
                                                        ),
                                                      );
                                                    } else {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            medicalProvider
                                                                    .error ??
                                                                'Failed to remove members'
                                                                    .tr(),
                                                          ),
                                                          backgroundColor:
                                                              AppColors.error,
                                                        ),
                                                      );
                                                    }
                                                  },
                                          icon:
                                              medicalProvider.isLoading
                                                  ? const SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                            Color
                                                          >(AppColors.error),
                                                    ),
                                                  )
                                                  : const Icon(
                                                    Icons.delete_forever,
                                                    color: AppColors.error,
                                                  ),
                                          label: Text(
                                            'Delete All'.tr(),
                                            style: const TextStyle(
                                              color: AppColors.error,
                                            ),
                                          ),
                                          style: TextButton.styleFrom(
                                            foregroundColor: AppColors.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    if (medicalProvider.memberList.isEmpty)
                                      Padding(
                                        padding: const EdgeInsets.all(32),
                                        child: Text(
                                          'No members added yet'.tr(),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      )
                                    else ...[
                                      ...medicalProvider.memberList
                                          .asMap()
                                          .entries
                                          .map((entry) {
                                            final index = entry.key;
                                            final member = entry.value;
                                            return _buildMemberCard(
                                              member,
                                              index,
                                              medicalProvider,
                                            );
                                          }),
                                      const SizedBox(height: 24),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed:
                                              medicalProvider.isLoading
                                                  ? null
                                                  : () => _verifyAllMembers(
                                                    context,
                                                    medicalProvider,
                                                  ),
                                          icon: const Icon(Icons.verified_user),
                                          label: Text('Verify All'.tr()),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            _buildNavigationButtons(context, medicalProvider),
                          ],
                        ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildPolicyDetailsSection([
    EndorsementsProvider? endorsementsProvider,
  ]) {
    final isArabic =
        Provider.of<LanguageProvider>(
          context,
          listen: false,
        ).locale.languageCode ==
        'ar';
    if (_isLoadingPolicy) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (_policyError != null) {
      return Card(
        color: AppColors.error.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.error, color: AppColors.error),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _policyError!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final provider =
        endorsementsProvider ??
        Provider.of<EndorsementsProvider>(context, listen: false);
    final endDetails = provider.bindInfoEndData?.endDetails;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.policy, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  'Policy Details'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Policy No'.tr(),
              endDetails?.policyNo?.toString() ??
                  _policy?.policyNo ??
                  widget.policyNo ??
                  'N/A',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Inception Date'.tr(),
              endDetails?.policyFromDate ?? _policy?.fromDate ?? 'N/A',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Expiry Date'.tr(),
              endDetails?.policyExpiryDate ?? _policy?.toDate ?? 'N/A',
            ),
            const SizedBox(height: 12),
            _buildEndorsementNoRow(
              endDetails?.endorsementNo ?? _endorsementNo ?? 'N/A',
              _hasPendingEndorsement,
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
  Widget _buildEndorsementNoRow(String value, bool hasPending) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Endorsement No'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: hasPending ? AppColors.warning : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
  Future<void> _handleCancelEndorsement() async {
    if (_endorsementNo == null || _endorsementNo!.isEmpty) {
      return;
    }
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Cancel'.tr()),
            content: Text(
              'Are you sure you want to cancel endorsement $_endorsementNo?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('No'.tr()),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                ),
                child: Text('Yes'.tr()),
              ),
            ],
          ),
    );
    if (shouldCancel != true) {
      return;
    }
    setState(() {
      _isCancelling = true;
    });
    try {
      final response = await MedicalService.cancelEndorsement(
        endorsementNo: _endorsementNo!,
      );
      if (!mounted) return;
      if (response.success && response.data != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data?.statusDesc ?? 'Endorsement cancelled successfully',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        final medicalProvider = Provider.of<MedicalProvider>(
          context,
          listen: false,
        );
        medicalProvider.setEndorsementContext(
          endorsementNo: null,
          policyNo: null,
          bindInfoEndData: null,
        );
        final policiesProvider = Provider.of<PoliciesProvider>(
          context,
          listen: false,
        );
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        final identityNo = authProvider.currentUser?.identityNo;
        final regNo = authProvider.regNo;
        final language = languageProvider.locale.languageCode;
        if (identityNo != null && identityNo.isNotEmpty) {
          await policiesProvider.fetchPolicies(
            identityNo,
            regNo: regNo,
            language: language,
          );
          final endorsementsProvider = Provider.of<EndorsementsProvider>(
            context,
            listen: false,
          );
          endorsementsProvider.setPolicies(policiesProvider.policies);
        }
        setState(() {
          _endorsementNo = null;
          _hasPendingEndorsement = false;
          _isCancelling = false;
        });
        await _loadPolicyDetails();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data?.statusDesc ??
                  response.message ??
                  'Failed to cancel endorsement',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() {
          _isCancelling = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error cancelling endorsement: $e'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() {
        _isCancelling = false;
      });
    }
  }
  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildMemberTypeSelection(MedicalProvider medicalProvider) {
    return SegmentedButton<String>(
      segments: [
        ButtonSegment(value: 'EMPLOYEE', label: Text('Employee'.tr())),
        ButtonSegment(value: 'DEPENDENT', label: Text('Dependent'.tr())),
      ],
      selected: {_selectedMemberType},
      onSelectionChanged: (Set<String> newSelection) {
        setState(() {
          _selectedMemberType = newSelection.first;
          _selectedEmployeeSponsorId = null;
          _selectedRelationCode = null;
        });
        medicalProvider.setMemberType(_selectedMemberType);
      },
    );
  }
  Widget _buildAddMemberForm(MedicalProvider medicalProvider) {
    final isArabic =
        Provider.of<LanguageProvider>(
          context,
          listen: false,
        ).locale.languageCode ==
        'ar';
    final memberId = _memberIdController.text.trim();
    final isHijriId = _isHijriIdentity(memberId);
    final isGregorianId = _isGregorianIdentity(memberId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add $_selectedMemberType'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _memberIdController,
                decoration: InputDecoration(
                  labelText: 'Member ID'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.badge),
                ),
                keyboardType: TextInputType.number,
                maxLength: 10,
                onChanged: (value) {
                  setState(() {});
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter member ID'.tr();
                  }
                  return Validators.validateDigits(
                    value,
                    maxLen: 10,
                    fieldName: 'Member ID',
                  );
                },
              ),
              const SizedBox(height: 16),
              if (isHijriId) ...[
                TextFormField(
                  controller: _dobController,
                  decoration: InputDecoration(
                    labelText: 'Date of Birth (Hijri - DD/MM/YYYY)'.tr(),
                    hintText: 'DD/MM/YYYY (Hijri)'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter date of birth'.tr();
                    }
                    final error = Validators.validateDdMmYyyy(
                      value,
                      isHijri: true,
                    );
                    if (error != null) {
                      return error;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              if (_selectedMemberType == 'DEPENDENT') ...[
                MedicalBottomSheetDropdown<RelationItem>(
                  items: medicalProvider.getRelationDDLByType('DEPENDENT'),
                  selectedValue: _selectedRelationCode?.toString(),
                  label: 'Relation'.tr(),
                  hint: 'Select Relation'.tr(),
                  errorText:
                      _hasAttemptedValidation && _selectedRelationCode == null
                          ? ('Please select relation'.tr())
                          : null,
                  isLoading: medicalProvider.isLoadingBindInfo,
                  getCode: (item) => item.code.toString(),
                  getDisplayText:
                      (item, language) =>
                          language == 'ar' && item.descAr != null
                              ? item.descAr!
                              : item.descEn,
                  onChanged: (value) {
                    if (value != null) {
                      final code = int.tryParse(value);
                      if (code != null) {
                        setState(() {
                          _selectedRelationCode = code;
                        });
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (context) {
                    final employees =
                        medicalProvider.memberList
                            .where(
                              (member) =>
                                  member.memberType == 'EMPLOYEE' &&
                                  member.identityNo != null,
                            )
                            .toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (employees.isNotEmpty) ...[
                          Builder(
                            builder: (context) {
                              if (_selectedEmployeeSponsorId != null) {
                                final selectedEmployeeExists = employees.any(
                                  (employee) =>
                                      employee.identityNo ==
                                      _selectedEmployeeSponsorId,
                                );
                                if (!selectedEmployeeExists) {
                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    if (mounted) {
                                      setState(() {
                                        _selectedEmployeeSponsorId = null;
                                      });
                                    }
                                  });
                                }
                              }
                              return MedicalBottomSheetDropdown<Member>(
                                items: employees,
                                selectedValue:
                                    _selectedEmployeeSponsorId?.toString(),
                                label: 'Sponsor ID (Select Employee)'.tr(),
                                hint: 'Select employee or enter below'.tr(),
                                errorText: null,
                                isLoading: false,
                                isEnabled: true,
                                getCode:
                                    (member) =>
                                        member.identityNo?.toString() ?? '',
                                getDisplayText: (member, language) {
                                  final name = member.name ?? 'Unknown';
                                  final id =
                                      member.identityNo?.toString() ?? '';
                                  return '$name (ID: $id)';
                                },
                                onChanged: (value) {
                                  if (value != null) {
                                    final identityNo = int.tryParse(value);
                                    if (identityNo != null) {
                                      setState(() {
                                        _selectedEmployeeSponsorId = identityNo;
                                        _sponsorIdController.clear();
                                      });
                                    }
                                  } else {
                                    setState(() {
                                      _selectedEmployeeSponsorId = null;
                                    });
                                  }
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                        TextFormField(
                          controller: _sponsorIdController,
                          decoration: InputDecoration(
                            labelText: 'Sponsor ID'.tr(),
                            hintText:
                                employees.isNotEmpty
                                    ? 'Or enter Sponsor ID manually'.tr()
                                    : 'Enter Sponsor ID'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.badge),
                          ),
                          keyboardType: TextInputType.number,
                          maxLength: 10,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (value) {
                            if (value.trim().isNotEmpty) {
                              setState(() {
                                _selectedEmployeeSponsorId = null;
                              });
                            }
                          },
                          validator: (value) {
                            if (_selectedEmployeeSponsorId == null &&
                                (value == null || value.trim().isEmpty)) {
                              return 'Please select an employee or enter Sponsor ID'
                                  .tr();
                            }
                            if (value != null && value.trim().isNotEmpty) {
                              return Validators.validateDigits(
                                value,
                                maxLen: 10,
                                fieldName: 'Sponsor ID',
                              );
                            }
                            return null;
                          },
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
              Card(
                color: AppColors.surface,
                child: SwitchListTile(
                  title: Text('Married'.tr()),
                  subtitle: Text('Is the member married?'.tr()),
                  value: _isMarried,
                  onChanged: (value) {
                    setState(() {
                      _isMarried = value;
                    });
                    medicalProvider.setIsMarried(value);
                  },
                ),
              ),
              const SizedBox(height: 16),
              MedicalBottomSheetDropdown<ClassItem>(
                items:
                    medicalProvider.bindInfoEndData?.classDDL ??
                    medicalProvider.classDDL,
                selectedValue: _selectedClassCode?.toString(),
                label: 'Insurance Class'.tr(),
                hint: 'Select insurance class'.tr(),
                errorText:
                    _hasAttemptedValidation && _selectedClassCode == null
                        ? ('Please select insurance class'.tr())
                        : null,
                isLoading: medicalProvider.isLoadingBindInfo,
                getCode: (item) => item.classCode.toString(),
                getDisplayText: (item, language) => item.displayName,
                onChanged: (value) {
                  if (value != null) {
                    final code = int.tryParse(value);
                    if (code != null) {
                      setState(() {
                        _selectedClassCode = code;
                      });
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mobileController,
                decoration: InputDecoration(
                  labelText: 'Mobile Number'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                maxLength: 10,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter mobile number'.tr();
                  }
                  final trimmedValue = value.trim();
                  if (!RegExp(r'^\d+$').hasMatch(trimmedValue)) {
                    return 'Mobile number must contain only digits'.tr();
                  }
                  if (trimmedValue.length != 10) {
                    return 'Mobile number must be exactly 10 digits'.tr();
                  }
                  if (!trimmedValue.startsWith('05')) {
                    return 'Mobile number must start with 05'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: medicalProvider.isLoading ? null : _saveAndAddMore,
                  icon: const Icon(Icons.save),
                  label: Text('Save and Add More'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildBulkUploadAccordion(context, medicalProvider),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildBulkUploadAccordion(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    return ExpansionTile(
      title: Text(
        'Bulk Upload Member Details with Excel Sheet'.tr(),
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      leading: Icon(Icons.upload_file, color: AppColors.primary),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Download the blank template and fill in the details as Excel sheet'
                    .tr(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _downloadTemplate(context),
                  icon: const Icon(Icons.download),
                  label: Text('Download Template'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Upload the file after filling all member details below'.tr(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              _buildFileUploadArea(context, medicalProvider, isArabic),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildFileUploadArea(
    BuildContext context,
    MedicalProvider medicalProvider,
    bool isArabic,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          color: AppColors.border,
          width: 2,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_upload, size: 48, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Drag and drop file here or click to select'.tr(),
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _pickExcelFile(context, medicalProvider),
            icon: const Icon(Icons.file_upload),
            label: Text('Select File'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            ),
          ),
        ],
      ),
    );
  }
  Future<void> _downloadTemplate(BuildContext context) async {
    try {
      String? templateUrl = _additionTemplateUrl;
      if (templateUrl == null || templateUrl.isEmpty) {
        final endorsementsProvider = Provider.of<EndorsementsProvider>(
          context,
          listen: false,
        );
        templateUrl = endorsementsProvider.endoAddBulkUrl;
      }
      Uint8List templateData;
      if (templateUrl != null && templateUrl.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text('Downloading template...'.tr()),
                ],
              ),
              duration: const Duration(seconds: 5),
            ),
          );
        }
        try {
          final dio = Dio();
          final response = await dio.get(
            templateUrl!,
            options: Options(responseType: ResponseType.bytes),
          );
          templateData = Uint8List.fromList(response.data);
        } catch (e) {
          AppLogger.d('Error downloading from URL: $e');
          final templateBytes = await rootBundle.load(
            'assets/MemberUploadSheet.xlsx',
          );
          templateData = templateBytes.buffer.asUint8List();
        }
      } else {
        final templateBytes = await rootBundle.load(
          'assets/MemberUploadSheet.xlsx',
        );
        templateData = templateBytes.buffer.asUint8List();
      }
      if (kIsWeb) {
        await download_helper.DownloadHelper.downloadBytes(
          templateData,
          'MemberUploadSheet.xlsx',
        );
      } else {
        throw UnimplementedError('Download not available on this platform');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Template downloaded successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading template: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  Future<void> _pickExcelFile(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.single;
        Uint8List? bytes;
        if (kIsWeb) {
          bytes = file.bytes;
        } else {
          if (file.path != null) {
            final fileObj = File(file.path!);
            bytes = await fileObj.readAsBytes();
          } else {
            throw Exception('File path not available');
          }
        }
        if (bytes != null) {
          await _processExcelFile(bytes, medicalProvider);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  int? _findColumn(Map<String, int> headerMap, List<String> possibleNames) {
    AppLogger.d(
      '🔍 [MEMBER_EXCEL] Searching for column with names: ${possibleNames.join(", ")}',
    );
    for (final name in possibleNames) {
      if (headerMap.containsKey(name)) {
        AppLogger.d(
          '✅ [MEMBER_EXCEL] Found column "$name" at index ${headerMap[name]}',
        );
        return headerMap[name];
      }
    }
    AppLogger.d(
      '⚠️ [MEMBER_EXCEL] Column not found with any of these names: ${possibleNames.join(", ")}',
    );
    return null;
  }
  Future<void> _processExcelFile(
    Uint8List bytes,
    MedicalProvider medicalProvider,
  ) async {
    if (_endorsementNo == null || _endorsementNo!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Endorsement not initialized. Please wait...'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    try {
      final decoder = SpreadsheetDecoder.decodeBytes(bytes);
      if (decoder.tables.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Excel file has no sheets'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final sheetName = decoder.tables.keys.first;
      final sheet = decoder.tables[sheetName]!;
      if (sheet.rows.length < 2) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Excel file has no data rows'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final headerRow = sheet.rows[0];
      final headerMap = <String, int>{};
      AppLogger.d('🔍 [MEMBER_EXCEL] Parsing Excel file header row...');
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Header row has ${headerRow.length} columns',
      );
      final allHeaders = <String>[];
      for (int i = 0; i < headerRow.length; i++) {
        final cellValue = headerRow[i]?.toString().trim() ?? '';
        final cellValueLower = cellValue.toLowerCase();
        if (cellValue.isNotEmpty) {
          headerMap[cellValueLower] = i;
          allHeaders.add('[$i] "$cellValue"');
          AppLogger.d(
            '🔍 [MEMBER_EXCEL] Header column $i: "$cellValue" (lowercase: "$cellValueLower")',
          );
        } else {
          allHeaders.add('[$i] (empty)');
        }
      }
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] All detected headers: ${allHeaders.join(", ")}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Header map keys: ${headerMap.keys.toList()}',
      );
      int? identityNoCol = _findColumn(headerMap, [
        'member id',
        'identity no',
        'identity number',
        'id',
        'memberid',
        'identityno',
        'identitynumber',
        'member_id',
        'identity_no',
        'identity_number',
      ]);
      int? sponsorNoCol = _findColumn(headerMap, [
        'sponsor id',
        'sponsor no',
        'sponsor number',
        'sponsorid',
        'sponsorno',
        'sponsornumber',
        'sponsor_id',
        'sponsor_no',
        'sponsor_number',
      ]);
      int? relationCol = _findColumn(headerMap, [
        'relation',
        'relationship',
        'rel',
        'relations',
      ]);
      int? marriedCol = _findColumn(headerMap, [
        'married',
        'marital status',
        'maritalstatus',
        'marital_status',
        'marital',
        'ismarried',
      ]);
      int? classCol = _findColumn(headerMap, [
        'insurance class',
        'class',
        'class code',
        'insuranceclass',
        'classcode',
        'insurance_class',
        'class_code',
        'insurancecode',
      ]);
      int? mobileCol = _findColumn(headerMap, [
        'mobile',
        'mobile number',
        'phone',
        'mobilenumber',
        'mobileno',
        'mobile_number',
        'mobile_no',
        'phonenumber',
        'phoneno',
        'contact',
      ]);
      int? dobCol = _findColumn(headerMap, [
        'dob',
        'date of birth',
        'birth date',
        'dateofbirth',
        'birthdate',
        'date_of_birth',
        'birth_date',
        'dobirth',
        'birthday',
        'dob(hijri) for saudis only',
      ]);
      int? nameCol = _findColumn(headerMap, [
        'name',
        'member name',
        'full name',
        'membername',
        'fullname',
        'member_name',
        'full_name',
        'english name',
        'englishname',
        'english_name',
      ]);
      AppLogger.d('🔍 [MEMBER_EXCEL] Column mappings:');
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Identity No: $identityNoCol ${identityNoCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Sponsor No: $sponsorNoCol ${sponsorNoCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Member Type: (AUTO-DERIVED from Sponsor ID comparison)',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Relation: $relationCol ${relationCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Married: $marriedCol ${marriedCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Class: $classCol ${classCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Mobile: $mobileCol ${mobileCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   DOB: $dobCol ${dobCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL]   Name: $nameCol ${nameCol != null ? "(found)" : "(NOT FOUND)"}',
      );
      final mainSponsorNo = medicalProvider.sponsorNo;
      if (mainSponsorNo == null || mainSponsorNo.isEmpty) {
        AppLogger.d('❌ [MEMBER_EXCEL] Main sponsor ID not found in provider');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Main sponsor ID not found. Please complete sponsor details first.',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Main sponsor ID for comparison: $mainSponsorNo',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Member Type logic: If row Sponsor ID == $mainSponsorNo → EMPLOYEE, else → DEPENDENT',
      );
      if (identityNoCol == null || sponsorNoCol == null) {
        final missingCols = <String>[];
        if (identityNoCol == null) {
          missingCols.add('Identity No/Member ID'.tr());
        }
        if (sponsorNoCol == null) {
          missingCols.add('Sponsor No/Sponsor ID'.tr());
        }
        AppLogger.d(
          '❌ [MEMBER_EXCEL] Required columns missing: ${missingCols.join(", ")}',
        );
        AppLogger.d(
          '❌ [MEMBER_EXCEL] Available headers in file: ${allHeaders.join(", ")}',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Required columns not found: ${missingCols.join(", ")}\nAvailable columns: ${headerRow.isNotEmpty ? allHeaders.take(10).join(", ") : "none"}',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      AppLogger.d('🔍 [MEMBER_EXCEL] PASS 1: Extracting all row data...');
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Total data rows: ${sheet.rows.length - 1}',
      );
      final rowDataList = <_RowData>[];
      for (int rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
        final row = sheet.rows[rowIndex];
        if (row.isEmpty) {
          AppLogger.d(
            '⚠️ [MEMBER_EXCEL] Row ${rowIndex + 1} is empty, skipping',
          );
          continue;
        }
        try {
          final identityNoStr =
              (identityNoCol < row.length
                  ? row[identityNoCol]?.toString().trim()
                  : null) ??
              '';
          if (identityNoStr.isEmpty) {
            AppLogger.d(
              '⚠️ [MEMBER_EXCEL] Row ${rowIndex + 1} - Identity No is empty, skipping',
            );
            continue;
          }
          final identityNo = int.tryParse(identityNoStr) ?? 0;
          if (identityNo == 0) {
            AppLogger.d(
              '⚠️ [MEMBER_EXCEL] Row ${rowIndex + 1} - Identity No "$identityNoStr" is not a valid number, skipping',
            );
            continue;
          }
          final sponsorNoStr =
              (sponsorNoCol < row.length
                  ? row[sponsorNoCol]?.toString().trim()
                  : null) ??
              '';
          final sponsorNo = int.tryParse(sponsorNoStr) ?? 0;
          if (sponsorNoStr.isEmpty || sponsorNo == 0) {
            AppLogger.d(
              '❌ [MEMBER_EXCEL] Row ${rowIndex + 1} - Sponsor ID is empty or invalid, skipping',
            );
            continue;
          }
          final relation =
              (relationCol != null && relationCol < row.length
                  ? row[relationCol]?.toString().trim()
                  : null) ??
              '';
          final marriedStr =
              (marriedCol != null && marriedCol < row.length
                  ? row[marriedCol]?.toString().trim().toUpperCase()
                  : null) ??
              'NO';
          final isMarried =
              marriedStr == 'YES' || marriedStr == 'Y' || marriedStr == 'TRUE';
          final classStr =
              (classCol != null && classCol < row.length
                  ? row[classCol]?.toString().trim()
                  : null) ??
              '';
          final mobileNo =
              (mobileCol != null && mobileCol < row.length
                  ? row[mobileCol]?.toString().trim()
                  : null) ??
              '';
          final dobStr =
              (dobCol != null && dobCol < row.length
                  ? row[dobCol]?.toString().trim()
                  : null) ??
              '';
          final name =
              (nameCol != null && nameCol < row.length
                  ? row[nameCol]?.toString().trim()
                  : null) ??
              '';
          rowDataList.add(
            _RowData(
              rowIndex: rowIndex + 1,
              identityNo: identityNo,
              sponsorNo: sponsorNo,
              sponsorNoStr: sponsorNoStr,
              relation: relation,
              isMarried: isMarried,
              classStr: classStr,
              mobileNo: mobileNo,
              dobStr: dobStr,
              name: name,
            ),
          );
          AppLogger.d(
            '✅ [MEMBER_EXCEL] PASS 1 - Row ${rowIndex + 1}: IdentityNo=$identityNo, SponsorNo=$sponsorNo, Relation="$relation"',
          );
        } catch (e) {
          AppLogger.d(
            '❌ [MEMBER_EXCEL] PASS 1 - Error extracting row ${rowIndex + 1}: $e',
          );
          continue;
        }
      }
      AppLogger.d(
        '✅ [MEMBER_EXCEL] PASS 1 completed: Extracted ${rowDataList.length} valid rows',
      );
      final allIdentityNos = rowDataList.map((row) => row.identityNo).toSet();
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] All Identity Numbers in sheet: ${allIdentityNos.toList()}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] PASS 2: Classifying members and creating requests...',
      );
      AppLogger.d('🔍 [MEMBER_EXCEL] Member Type derivation logic:');
      AppLogger.d(
        '   1. If Sponsor ID == main sponsor ID ($mainSponsorNo) → EMPLOYEE',
      );
      AppLogger.d(
        '   2. If Sponsor ID (as integer) matches an EMPLOYEE\'s Identity Number → DEPENDENT',
      );
      AppLogger.d(
        '   3. Otherwise → EMPLOYEE (with different Sponsor ID - allowed)',
      );
      final memberClassifications = <int, String>{};
      for (final rowData in rowDataList) {
        String memberType;
        if (rowData.sponsorNoStr == mainSponsorNo) {
          memberType = 'EMPLOYEE';
        } else if (rowData.sponsorNo > 0 &&
            allIdentityNos.contains(rowData.sponsorNo)) {
          memberType = 'DEPENDENT';
        } else {
          memberType = 'EMPLOYEE';
        }
        memberClassifications[rowData.identityNo] = memberType;
      }
      final employeeIdentityNosFromUpload =
          memberClassifications.entries
              .where((entry) => entry.value == 'EMPLOYEE')
              .map((entry) => entry.key)
              .toSet();
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] EMPLOYEE Identity Numbers from upload: ${employeeIdentityNosFromUpload.toList()}',
      );
      final employeeIdentityNosFromExisting =
          medicalProvider.memberList
              .where(
                (member) =>
                    member.memberType == 'EMPLOYEE' &&
                    member.identityNo != null,
              )
              .map((member) => member.identityNo!)
              .toSet();
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] EMPLOYEE Identity Numbers from existing member list: ${employeeIdentityNosFromExisting.toList()}',
      );
      final allEmployeeIdentityNos = {
        ...employeeIdentityNosFromUpload,
        ...employeeIdentityNosFromExisting,
      };
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Combined EMPLOYEE Identity Numbers (upload + existing): ${allEmployeeIdentityNos.toList()}',
      );
      final members = <MedicalMemberRequest>[];
      final validationErrors = <String>[];
      final classDDL =
          medicalProvider.bindInfoEndData?.classDDL ?? medicalProvider.classDDL;
      for (final rowData in rowDataList) {
        try {
          String memberType;
          String derivationReason;
          if (rowData.sponsorNoStr == mainSponsorNo) {
            memberType = 'EMPLOYEE';
            derivationReason =
                'Sponsor ID "${rowData.sponsorNoStr}" matches main sponsor ID "$mainSponsorNo"';
            AppLogger.d(
              '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex}: EMPLOYEE ($derivationReason)',
            );
          } else if (rowData.sponsorNo > 0 &&
              allIdentityNos.contains(rowData.sponsorNo)) {
            memberType = 'DEPENDENT';
            derivationReason =
                'Sponsor ID "${rowData.sponsorNoStr}" matches Identity Number ${rowData.sponsorNo} of another person in sheet';
            if (!allEmployeeIdentityNos.contains(rowData.sponsorNo)) {
              final errorMsg =
                  'Row ${rowData.rowIndex}: DEPENDENT member has Sponsor ID "${rowData.sponsorNoStr}" that does not match any EMPLOYEE\'s Identity Number in the upload or existing member list';
              AppLogger.d('❌ [MEMBER_EXCEL] $errorMsg');
              validationErrors.add(errorMsg);
              continue;
            }
            AppLogger.d(
              '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex}: DEPENDENT ($derivationReason)',
            );
          } else {
            memberType = 'EMPLOYEE';
            derivationReason =
                'Sponsor ID "${rowData.sponsorNoStr}" does not match main sponsor ID "$mainSponsorNo" and does not match any Identity Number in sheet → EMPLOYEE';
            AppLogger.d(
              '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex}: EMPLOYEE ($derivationReason)',
            );
          }
          String relationDescription;
          int relationCode;
          if (rowData.relation.isNotEmpty) {
            relationDescription = rowData.relation;
            relationCode = 1;
            final allRelations = medicalProvider.getRelationDDL();
            AppLogger.d(
              '🔍 [MEMBER_EXCEL] Row ${rowData.rowIndex}: Filtering relations for memberType="$memberType"',
            );
            AppLogger.d(
              '🔍 [MEMBER_EXCEL] Total relations in DDL: ${allRelations.length}',
            );
            final filteredRelations =
                allRelations
                    .where(
                      (item) =>
                          item.memberType.trim().toUpperCase() ==
                          memberType.trim().toUpperCase(),
                    )
                    .toList();
            AppLogger.d(
              '🔍 [MEMBER_EXCEL] Filtered relations for "$memberType": ${filteredRelations.length}',
            );
            if (filteredRelations.isEmpty) {
              AppLogger.d(
                '❌ [MEMBER_EXCEL] No relations found for memberType="$memberType"',
              );
              AppLogger.d(
                '   Available memberTypes: ${allRelations.map((r) => r.memberType).toSet().toList()}',
              );
            }
            if (filteredRelations.isNotEmpty) {
              final relationLower = rowData.relation.toLowerCase().trim();
              try {
                final matchedItem = filteredRelations.firstWhere(
                  (item) =>
                      item.descEn.toLowerCase() == relationLower ||
                      (item.descAr != null &&
                          item.descAr!.toLowerCase() == relationLower),
                );
                relationCode = matchedItem.code;
              } catch (e) {
                try {
                  final matchedItem = filteredRelations.firstWhere(
                    (item) =>
                        item.descEn.toLowerCase().contains(relationLower) ||
                        relationLower.contains(item.descEn.toLowerCase()) ||
                        (item.descAr != null &&
                            (item.descAr!.toLowerCase().contains(
                                  relationLower,
                                ) ||
                                relationLower.contains(
                                  item.descAr!.toLowerCase(),
                                ))),
                  );
                  relationCode = matchedItem.code;
                } catch (e2) {
                  try {
                    final firstRelation = filteredRelations.first;
                    relationCode = firstRelation.code;
                  } catch (e3) {}
                }
              }
            }
          } else {
            relationDescription = '';
            relationCode = 1;
            try {
              final defaultRelation = medicalProvider
                  .getRelationDDL()
                  .firstWhere(
                    (item) =>
                        item.memberType.trim().toUpperCase() ==
                        memberType.trim().toUpperCase(),
                  );
              relationCode = defaultRelation.code;
              relationDescription = defaultRelation.descEn;
            } catch (e) {}
          }
          String className = '';
          int classCode = 0;
          if (rowData.classStr.isNotEmpty) {
            final parsedCode = int.tryParse(rowData.classStr);
            if (parsedCode != null) {
              try {
                final classItem = classDDL.firstWhere(
                  (item) => item.classCode == parsedCode,
                );
                className = classItem.className;
                classCode = classItem.classCode;
              } catch (e) {}
            }
            if (className.isEmpty) {
              final classStrLower = rowData.classStr.toLowerCase().trim();
              final classStrWords = classStrLower.split(RegExp(r'[\s\-_]+'));
              try {
                final classItem = classDDL.firstWhere(
                  (item) =>
                      item.displayName.toLowerCase().trim() == classStrLower ||
                      item.className.toLowerCase().trim() == classStrLower,
                );
                className = classItem.className;
                classCode = classItem.classCode;
              } catch (e) {
                try {
                  final classItem = classDDL.firstWhere(
                    (item) =>
                        item.displayName.toLowerCase().contains(
                          classStrLower,
                        ) ||
                        item.className.toLowerCase().contains(classStrLower) ||
                        classStrLower.contains(
                          item.displayName.toLowerCase().trim(),
                        ) ||
                        classStrLower.contains(
                          item.className.toLowerCase().trim(),
                        ),
                  );
                  className = classItem.className;
                  classCode = classItem.classCode;
                } catch (e2) {
                  try {
                    final classItem = classDDL.firstWhere((item) {
                      final itemDisplayLower = item.displayName.toLowerCase();
                      final itemClassLower = item.className.toLowerCase();
                      return classStrWords.any(
                        (word) =>
                            word.isNotEmpty &&
                            (itemDisplayLower.contains(word) ||
                                itemClassLower.contains(word) ||
                                itemDisplayLower
                                    .split(RegExp(r'[\s\-_]+'))
                                    .contains(word) ||
                                itemClassLower
                                    .split(RegExp(r'[\s\-_]+'))
                                    .contains(word)),
                      );
                    });
                    className = classItem.className;
                    classCode = classItem.classCode;
                  } catch (e3) {}
                }
              }
            }
          }
          if (classCode == 0 || className.isEmpty) {
            final errorMsg =
                'Row ${rowData.rowIndex}: Invalid class "${rowData.classStr}". Class not found in available classes.';
            AppLogger.d('❌ [MEMBER_EXCEL] $errorMsg');
            validationErrors.add(errorMsg);
            continue;
          }
          String? birthDateH;
          if (rowData.dobStr.trim().isNotEmpty) {
            try {
              birthDateH = DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(
                rowData.dobStr.trim(),
              );
            } catch (e) {
              birthDateH = null;
            }
          }
          final identityNoStr = rowData.identityNo.toString();
          if (identityNoStr.startsWith('1')) {
            if (birthDateH == null || birthDateH.isEmpty) {
              final errorMsg =
                  'Row ${rowData.rowIndex}: Date of birth is required for identity number starting with 1';
              AppLogger.d('❌ [MEMBER_EXCEL] $errorMsg');
              validationErrors.add(errorMsg);
              continue;
            }
          }
          List<request_models.HdfAnswer>? hdfAnswers;
          final hdfQuestions = medicalProvider.getHdfDDL();
          if (hdfQuestions.isNotEmpty) {
            hdfAnswers =
                hdfQuestions.map((hdfItem) {
                  return request_models.HdfAnswer(
                    identityNo: rowData.identityNo,
                    code: hdfItem.questionNo ?? 0,
                    value: 'N',
                  );
                }).toList();
          } else {
            hdfAnswers = [
              request_models.HdfAnswer(
                identityNo: rowData.identityNo,
                code: 0,
                value: 'N',
              ),
            ];
          }
          final memberRequest = MedicalMemberRequest(
            memberType: memberType,
            idTypeCode: 1,
            identityNo: rowData.identityNo,
            sponsorNo: rowData.sponsorNo,
            idExpiry: '',
            birthDateG: '',
            birthDateH: birthDateH ?? '',
            name: rowData.name.isNotEmpty ? rowData.name : '',
            className: className,
            classCode: classCode,
            relation: relationDescription,
            relationCode: relationCode,
            genderCode: 1,
            nationalityCode: 1,
            occupationCode: 1,
            maritalStatusCode: rowData.isMarried ? 1 : 0,
            mobileNo: rowData.mobileNo.isNotEmpty ? rowData.mobileNo : '',
            buildingNo: 0,
            street: '',
            district: '',
            cityCode: 0,
            zipCode: 0,
            unitNo: 0,
            additionalNo: 0,
            weight: 0,
            height: 0,
            isVerified: false,
            maritalStatus: rowData.isMarried ? 'Married'.tr() : 'Single'.tr(),
            hdf: hdfAnswers,
          );
          members.add(memberRequest);
        } catch (e) {
          AppLogger.d(
            '❌ [MEMBER_EXCEL] PASS 2 - Error processing row ${rowData.rowIndex}: $e',
          );
          continue;
        }
      }
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Total members extracted: ${members.length}',
      );
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Total validation errors: ${validationErrors.length}',
      );
      if (validationErrors.isNotEmpty) {
        final errorMessage =
            validationErrors.length == 1
                ? validationErrors.first
                : '${validationErrors.length} rows have validation errors:\n${validationErrors.take(5).join('\n')}${validationErrors.length > 5 ? '\n... and ${validationErrors.length - 5} more' : ''}';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 10),
            ),
          );
        }
        if (members.isEmpty) {
          return;
        }
      }
      if (members.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No valid members found in Excel file'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final employeeCount =
          members.where((m) => m.memberType == 'EMPLOYEE').length;
      if (employeeCount == 0) {
        final errorMsg =
            'At least one employee must be present in the upload.'.tr();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      AppLogger.d(
        '🔍 [MEMBER_EXCEL] Converting to Member objects and merging with existing members...',
      );
      final existingMembersMap = <int, int>{};
      for (int i = 0; i < medicalProvider.memberList.length; i++) {
        final member = medicalProvider.memberList[i];
        if (member.identityNo != null) {
          existingMembersMap[member.identityNo!] = i;
        }
      }
      final updatedMemberIds = <int>{};
      for (final memberRequest in members) {
        final hdfAnswers =
            memberRequest.hdf?.map((hdf) {
              return HdfAnswer(
                identityNo: hdf.identityNo.toString(),
                questionNo: hdf.code,
                diagnosisDesc:
                    hdf.value == 'Y' || hdf.value == 'True' ? hdf.value : null,
                otherNotes: null,
              );
            }).toList();
        final identityNo = memberRequest.identityNo;
        final existingIndex = existingMembersMap[identityNo];
        if (existingIndex != null) {
          final updatedMember = Member(
            memberType: memberRequest.memberType,
            idTypeCode: memberRequest.idTypeCode,
            identityNo: identityNo,
            sponsorNo: memberRequest.sponsorNo,
            idExpiry:
                memberRequest.idExpiry.isEmpty ? null : memberRequest.idExpiry,
            birthDateG: null,
            birthDateH:
                memberRequest.birthDateH.isEmpty
                    ? null
                    : memberRequest.birthDateH,
            name: memberRequest.name.isNotEmpty ? memberRequest.name : null,
            className: memberRequest.className,
            classCode: memberRequest.classCode,
            relation:
                memberRequest.relation.isNotEmpty
                    ? memberRequest.relation
                    : null,
            relationCode: memberRequest.relationCode,
            genderCode: memberRequest.genderCode,
            nationalityCode: memberRequest.nationalityCode,
            occupationCode: memberRequest.occupationCode,
            maritalStatusCode: memberRequest.maritalStatusCode,
            mobileNo:
                memberRequest.mobileNo.isNotEmpty
                    ? memberRequest.mobileNo
                    : null,
            buildingNo: memberRequest.buildingNo,
            street:
                memberRequest.street.isNotEmpty ? memberRequest.street : null,
            district:
                memberRequest.district.isNotEmpty
                    ? memberRequest.district
                    : null,
            cityCode: memberRequest.cityCode,
            zipCode: memberRequest.zipCode,
            unitNo: memberRequest.unitNo,
            additionalNo: memberRequest.additionalNo,
            weight: memberRequest.weight.toDouble(),
            height: memberRequest.height.toDouble(),
            isVerified: false,
            maritalStatus: memberRequest.maritalStatus,
            hdf: hdfAnswers,
          );
          medicalProvider.updateMemberByIdentityNo(identityNo, updatedMember);
          updatedMemberIds.add(identityNo);
        } else {
          final newMember = Member(
            memberType: memberRequest.memberType,
            idTypeCode: memberRequest.idTypeCode,
            identityNo: identityNo,
            sponsorNo: memberRequest.sponsorNo,
            idExpiry:
                memberRequest.idExpiry.isEmpty ? null : memberRequest.idExpiry,
            birthDateG: null,
            birthDateH:
                memberRequest.birthDateH.isEmpty
                    ? null
                    : memberRequest.birthDateH,
            name: memberRequest.name,
            className: memberRequest.className,
            classCode: memberRequest.classCode,
            relation: memberRequest.relation,
            relationCode: memberRequest.relationCode,
            genderCode: memberRequest.genderCode,
            nationalityCode: memberRequest.nationalityCode,
            occupationCode: memberRequest.occupationCode,
            maritalStatusCode: memberRequest.maritalStatusCode,
            mobileNo:
                memberRequest.mobileNo.isNotEmpty
                    ? memberRequest.mobileNo
                    : null,
            buildingNo: memberRequest.buildingNo,
            street:
                memberRequest.street.isNotEmpty ? memberRequest.street : null,
            district:
                memberRequest.district.isNotEmpty
                    ? memberRequest.district
                    : null,
            cityCode: memberRequest.cityCode,
            zipCode: memberRequest.zipCode,
            unitNo: memberRequest.unitNo,
            additionalNo: memberRequest.additionalNo,
            weight: memberRequest.weight.toDouble(),
            height: memberRequest.height.toDouble(),
            isVerified: false,
            maritalStatus: memberRequest.maritalStatus,
            hdf: hdfAnswers,
          );
          medicalProvider.addMember(newMember);
          updatedMemberIds.add(identityNo);
        }
      }
      final newMembersCount =
          members.length -
          updatedMemberIds.length +
          (members.length - existingMembersMap.length);
      final updatedCount = updatedMemberIds.length;
      AppLogger.d(
        '✅ [MEMBER_EXCEL] Successfully processed ${members.length} member(s) from Excel ($updatedCount updated, ${newMembersCount > 0 ? newMembersCount : 0} new)',
      );
      _memberIdController.clear();
      _sponsorIdController.clear();
      _mobileController.clear();
      _dobController.clear();
      setState(() {
        _isMarried = false;
        _selectedClassCode = null;
        _selectedRelationCode = null;
        _selectedEmployeeSponsorId = null;
        _hasAttemptedValidation = false;
      });
      Future.microtask(() {
        if (mounted) {
          _formKey.currentState?.reset();
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Successfully processed ${members.length} member(s) from Excel. Please verify all members before proceeding.'
                  .tr(),
            ),
            backgroundColor: AppColors.success,
          ),
        );
        setState(() {});
      }
    } catch (e) {
      AppLogger.d('Error processing Excel file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing Excel file: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  Widget _buildMemberCard(
    Member member,
    int index,
    MedicalProvider medicalProvider,
  ) {
    final isVerified = member.isVerified == true;
    final memberType =
        member.memberType ??
        (member.sponsorNo == int.tryParse(medicalProvider.sponsorNo ?? '0')
            ? 'EMPLOYEE'
            : 'DEPENDENT');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor:
                          isVerified
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.warning.withOpacity(0.1),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color:
                              isVerified
                                  ? AppColors.success
                                  : AppColors.warning,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (isVerified)
                      Row(
                        children: [
                          Icon(
                            Icons.verified,
                            color: AppColors.success,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Verified'.tr(),
                            style: TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: AppColors.primary),
                      onPressed: () {
                        _showEditMemberBottomSheet(
                          context,
                          member,
                          index,
                          medicalProvider,
                        );
                      },
                      tooltip:
                          isVerified
                              ? 'Edit member (will require re-verification)'
                                  .tr()
                              : 'Edit member'.tr(),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.error),
                      onPressed:
                          medicalProvider.isLoading
                              ? null
                              : () async {
                                final authProvider = Provider.of<AuthProvider>(
                                  context,
                                  listen: false,
                                );
                                final regNo = authProvider.regNo ?? '';
                                if (regNo.isEmpty ||
                                    _endorsementNo == null ||
                                    widget.policyNo == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Missing required information to remove member'
                                            .tr(),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                                final success = await medicalProvider
                                    .removeMemberWithApi(
                                      index: index,
                                      regNo: regNo,
                                      policyNo: widget.policyNo!,
                                      endorsementNo: _endorsementNo!,
                                    );
                                if (!mounted) return;
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Member removed successfully'.tr(),
                                      ),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        medicalProvider.error ??
                                            'Failed to remove member'.tr(),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              },
                      tooltip: 'Delete member'.tr(),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMemberDetailRow(
              'Identity Number'.tr(),
              member.identityNo?.toString() ?? 'N/A',
            ),
            _buildMemberDetailRow('Member Type'.tr(), memberType),
            _buildMemberDetailRow('Relation'.tr(), member.relation ?? 'N/A'),
            _buildMemberDetailRow('Class'.tr(), member.className ?? 'N/A'),
            _buildMemberDetailRow(
              'Sponsor ID'.tr(),
              member.sponsorNo?.toString() ?? 'N/A',
            ),
            if (member.remarks != null &&
                member.remarks != 'null' &&
                member.remarks!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      isVerified
                          ? AppColors.success.withOpacity(0.1)
                          : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        isVerified
                            ? AppColors.success.withOpacity(0.3)
                            : AppColors.error.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isVerified ? Icons.check_circle : Icons.error_outline,
                      color: isVerified ? AppColors.success : AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Remarks'.tr(),
                            style: TextStyle(
                              color:
                                  isVerified
                                      ? AppColors.success
                                      : AppColors.error,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            member.remarks!,
                            style: TextStyle(
                              color:
                                  isVerified
                                      ? AppColors.success
                                      : AppColors.error,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!isVerified &&
                (member.remarks == null ||
                    member.remarks == 'null' ||
                    member.remarks!.isEmpty)) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Please edit this because this is not verified'.tr(),
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  Widget _buildMemberDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildInfoChip(String label, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? AppColors.surfaceVariant).withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color ?? AppColors.border, width: 1),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) {
    final isArabic =
        Provider.of<LanguageProvider>(
          context,
          listen: false,
        ).locale.languageCode ==
        'ar';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed:
                  () => NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/policies',
                  ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Back'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: medicalProvider.isLoading ? null : _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child:
                  medicalProvider.isLoading
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : Text('Next'.tr()),
            ),
          ),
        ],
      ),
    );
  }
}