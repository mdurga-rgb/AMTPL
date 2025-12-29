import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/medical/medical_member_response.dart';
import '../../models/medical/medical_bind_info_response.dart';
import '../../models/medical/medical_member_request.dart'
    show MedicalMemberRequest;
import '../../models/medical/medical_member_request.dart'
    as request_models
    show HdfAnswer;
import '../../screens/widgets/medical_bottom_sheet_dropdown.dart';
import '../../core/utils/date_conversion_utils.dart';
import '../../core/utils/validators.dart';
import 'package:flutter/services.dart' show rootBundle, TextInputFormatter;
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/utils/app_logger.dart';
import 'download_helper_stub.dart'
    if (dart.library.html) 'download_helper_web.dart'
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
class MedicalMemberDetailsScreen extends StatefulWidget {
  const MedicalMemberDetailsScreen({super.key});
  @override
  State<MedicalMemberDetailsScreen> createState() =>
      _MedicalMemberDetailsScreenState();
}
class _MedicalMemberDetailsScreenState
    extends State<MedicalMemberDetailsScreen> {
  String _selectedMemberType = 'EMPLOYEE';
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _sponsorIdController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController();
  final _memberIdFocusNode = FocusNode();
  final _sponsorIdFocusNode = FocusNode();
  final _mobileFocusNode = FocusNode();
  final _dobFocusNode = FocusNode();
  bool _isDobFieldVisible = true;
  bool _isMarried = false;
  int? _selectedClassCode;
  int? _selectedRelationCode;
  int? _selectedEmployeeSponsorId;
  bool _hasAttemptedValidation = false;
  bool _hasLoadedMembers = false;
  @override
  void initState() {
    super.initState();
    _isDobFieldVisible = _memberIdController.text.trim().startsWith('1');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMemberDetails();
    });
  }
  @override
  void dispose() {
    _memberIdController.dispose();
    _sponsorIdController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _memberIdFocusNode.dispose();
    _sponsorIdFocusNode.dispose();
    _mobileFocusNode.dispose();
    _dobFocusNode.dispose();
    super.dispose();
  }
  Future<void> _loadMemberDetails() async {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (medicalProvider.regNo == null) {
      return;
    }
    if (medicalProvider.hdfDDL.isEmpty && medicalProvider.sponsorNo != null) {
      AppLogger.d(
        '⚠️ [MEMBER_DETAILS] HDF DDL empty, loading bind info to ensure valid HDF structure...',
      );
      try {
        await medicalProvider.loadBindInfo(
          regNo: medicalProvider.regNo!.toString(),
          insuredIdNo: medicalProvider.sponsorNo!,
        );
      } catch (e) {
        AppLogger.d('❌ [MEMBER_DETAILS] Failed to load bind info: $e');
      }
    }
    if (medicalProvider.quotationId == null ||
        medicalProvider.quotationId == 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Quotation ID is required. Please go back and complete company details.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final isEditMode = medicalProvider.isEditMode;
    final isNewFlow = medicalProvider.isNewFlow;
    final editQuoteData = medicalProvider.editQuoteData;
    final memberCount = medicalProvider.memberList.length;
    AppLogger.d('🔍 [MEMBER_DETAILS] ========== FLOW DETECTION ==========');
    AppLogger.d('🔍 [MEMBER_DETAILS] isEditMode: $isEditMode');
    AppLogger.d('🔍 [MEMBER_DETAILS] isNewFlow: $isNewFlow');
    AppLogger.d(
      '🔍 [MEMBER_DETAILS] editQuoteData: ${editQuoteData != null ? "exists" : "null"}',
    );
    AppLogger.d('🔍 [MEMBER_DETAILS] Member count in provider: $memberCount');
    if (editQuoteData != null) {
      AppLogger.d(
        '🔍 [MEMBER_DETAILS] editQuoteData.memberList: ${editQuoteData.memberList?.length ?? 0} members',
      );
    }
    AppLogger.d('🔍 [MEMBER_DETAILS] ====================================');
    if (isEditMode) {
      AppLogger.d(
        '✅ [MEMBER_DETAILS] Edit mode: Member list already populated from editQuoteData (${medicalProvider.memberList.length} members)',
      );
      if (medicalProvider.memberList.isNotEmpty) {
        setState(() {
          _hasLoadedMembers = true;
        });
        AppLogger.d(
          '✅ [MEMBER_DETAILS] Set _hasLoadedMembers = true for edit mode with ${medicalProvider.memberList.length} members',
        );
      } else {
        AppLogger.d(
          '⚠️ [MEMBER_DETAILS] Edit mode but member list is empty - _hasLoadedMembers remains false',
        );
      }
      return;
    }
    if (medicalProvider.quotationId != null) {
      if (medicalProvider.memberList.isNotEmpty) {
        final currentQuotationId = medicalProvider.quotationId;
        AppLogger.d(
          '🔍 [MEMBER_DETAILS] Members exist in provider (${medicalProvider.memberList.length} members) - validating they belong to quotation $currentQuotationId',
        );
        final success = await medicalProvider.loadMemberDetails(
          regNo: medicalProvider.regNo!,
          quotationId: currentQuotationId!,
          forceReload: false,
        );
        if (success && medicalProvider.memberList.isNotEmpty) {
          AppLogger.d(
            '✅ [MEMBER_DETAILS] Members validated and preserved (${medicalProvider.memberList.length} members) for quotation $currentQuotationId',
          );
          _hasLoadedMembers = true;
          return;
        } else if (success && medicalProvider.memberList.isEmpty) {
          AppLogger.d(
            '✅ [MEMBER_DETAILS] Members were cleared due to quotation/sponsor mismatch - will load fresh',
          );
        }
      }
      if (medicalProvider.membersIntentionallyCleared) {
        AppLogger.d(
          '✅ [MEMBER_DETAILS] Members were intentionally cleared by user, preserving empty list and skipping API call',
        );
        _hasLoadedMembers = true;
        return;
      }
      final success = await medicalProvider.loadMemberDetails(
        regNo: medicalProvider.regNo!,
        quotationId: medicalProvider.quotationId!,
        forceReload: false,
      );
      if (success) {
        _hasLoadedMembers = true;
      }
    }
  }
  Future<void> _saveAndAddMore() async {
    setState(() {
      _hasAttemptedValidation = true;
    });
    if (_selectedMemberType == 'DEPENDENT' &&
        _selectedEmployeeSponsorId == null) {
      final employees =
          Provider.of<MedicalProvider>(context, listen: false).memberList
              .where(
                (member) =>
                    member.memberType == 'EMPLOYEE' &&
                    member.identityNo != null,
              )
              .toList();
      if (employees.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No employees found. Please add an Employee first.'.tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select an employee as sponsor.'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }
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
      final relationItem = medicalProvider.relationDDL.firstWhere(
        (item) => item.code == relationCode && item.memberType == 'DEPENDENT',
        orElse:
            () => RelationItem(
              code: relationCode,
              descEn: '',
              memberType: 'DEPENDENT',
            ),
      );
      relationDescription = relationItem.descEn;
    } else if (_selectedMemberType == 'EMPLOYEE') {
      final employeeRelations =
          medicalProvider.relationDDL
              .where((item) => item.memberType == 'EMPLOYEE')
              .toList();
      if (employeeRelations.isNotEmpty) {
        try {
          final principalRelation = employeeRelations.firstWhere(
            (item) => item.code == 1,
          );
          relationCode = principalRelation.code;
          relationDescription = principalRelation.descEn;
          AppLogger.d(
            '✅ [MEMBER_MANUAL] Found PRINCIPAL relation for EMPLOYEE: Code=$relationCode, Desc="$relationDescription"',
          );
        } catch (e) {
          final firstRelation = employeeRelations.first;
          relationCode = firstRelation.code;
          relationDescription = firstRelation.descEn;
          AppLogger.d(
            '⚠️ [MEMBER_MANUAL] PRINCIPAL (Code 1) not found, using first EMPLOYEE relation as fallback: Code=$relationCode, Desc="$relationDescription"',
          );
        }
      } else {
        relationCode = 1;
        relationDescription = 'PRINCIPAL';
        AppLogger.d(
          '⚠️ [MEMBER_MANUAL] No EMPLOYEE relations in relationDDL, using Code 1 (PRINCIPAL) as fallback',
        );
      }
    }
    String className = '';
    if (_selectedClassCode != null && _selectedClassCode! > 0) {
      try {
        final classItem = medicalProvider.classDDL.firstWhere(
          (item) => item.classCode == _selectedClassCode,
        );
        className = classItem.className;
      } catch (e) {
        AppLogger.d(
          '⚠️ [MEMBER] Class not found for classCode: $_selectedClassCode',
        );
      }
    }
    String? birthDateG;
    String? birthDateH;
    final dobInput = _dobController.text.trim();
    if (dobInput.isNotEmpty) {
      try {
        birthDateH = DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(dobInput);
        if (birthDateH == null) {
          AppLogger.d('⚠️ [MEMBER] Error parsing Hijri DOB: $dobInput');
        } else {
          AppLogger.d('✅ [MEMBER] Parsed Hijri DOB: $dobInput -> $birthDateH');
        }
        birthDateG = null;
      } catch (e) {
        AppLogger.d('⚠️ [MEMBER] Error parsing Hijri DOB: $e');
        birthDateH = null;
        birthDateG = null;
      }
    }
    if (birthDateH == null || birthDateH.isEmpty) {
      final existingMember = medicalProvider.memberList.firstWhere(
        (member) => member.identityNo == identityNo,
        orElse: () => Member(),
      );
      if (existingMember.identityNo != null) {
        if (birthDateH == null || birthDateH.isEmpty) {
          birthDateH = existingMember.birthDateH;
        }
        birthDateG = null;
      }
    }
    final birthDateGFinal = '';
    final birthDateHFinal =
        (birthDateH == null || birthDateH.isEmpty) ? '' : birthDateH;
    final quotationId = medicalProvider.quotationId;
    if (quotationId == null || quotationId == 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Quotation ID is required. Please go back and complete company details.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final existingMember = medicalProvider.memberList.firstWhere(
      (member) => member.identityNo == identityNo,
      orElse: () => Member(),
    );
    final sponsorNo =
        _selectedMemberType == 'DEPENDENT'
            ? (_selectedEmployeeSponsorId ??
                (int.tryParse(_sponsorIdController.text) ?? 0))
            : (int.tryParse(medicalProvider.sponsorNo ?? '0') ?? 0);
    final hdfAnswers = <HdfAnswer>[];
    final member = Member(
      memberType: _selectedMemberType,
      idTypeCode: 1,
      identityNo: identityNo,
      sponsorNo: sponsorNo,
      idExpiry: existingMember.idExpiry,
      birthDateG: birthDateGFinal.isEmpty ? null : birthDateGFinal,
      birthDateH: birthDateHFinal.isEmpty ? null : birthDateHFinal,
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
    final employees =
        medicalProvider.memberList
            .where(
              (member) =>
                  member.memberType == 'EMPLOYEE' && member.identityNo != null,
            )
            .toList();
    final employeeMap = <int, Member>{};
    for (final employee in employees) {
      if (employee.identityNo != null) {
        employeeMap[employee.identityNo!] = employee;
      }
    }
    for (final member in members) {
      if (member.memberType != 'DEPENDENT') {
        continue;
      }
      final dependentIdentityNo = member.identityNo;
      final sponsorNo = member.sponsorNo;
      if (sponsorNo == null || sponsorNo == 0) {
        validationErrors.add(
          'Dependent with Identity Number ${dependentIdentityNo ?? 'N/A'} has invalid Sponsor ID. Please select a valid employee as sponsor.'
              .tr(),
        );
        continue;
      }
      final employee = employeeMap[sponsorNo];
      if (employee == null) {
        validationErrors.add(
          'Employee with Sponsor ID $sponsorNo is not found in the member list. Please add the employee first.'
              .tr(),
        );
        continue;
      }
      final dependentClassCode = member.classCode ?? 0;
      final employeeClassCode = employee.classCode ?? 0;
      if (dependentClassCode != employeeClassCode) {
        final dependentClassName = member.className ?? 'N/A';
        final employeeClassName = employee.className ?? 'N/A';
        validationErrors.add(
          'Dependent\'s class code ($dependentClassCode - $dependentClassName) does not match employee\'s class code ($employeeClassCode - $employeeClassName). Please ensure both have the same class.'
              .tr(),
        );
      }
    }
    return validationErrors;
  }
  Future<void> _verifyAllMembers(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) async {
    final isEditMode = medicalProvider.isEditMode;
    List<Member> membersToVerify;
    List<Member> unverifiedMembersForValidation;
    if (isEditMode) {
      membersToVerify =
          medicalProvider.memberList
              .where((member) => medicalProvider.shouldVerifyMember(member))
              .toList();
      unverifiedMembersForValidation =
          membersToVerify.where((member) => member.isVerified != true).toList();
    } else {
      membersToVerify = medicalProvider.memberList;
      unverifiedMembersForValidation =
          membersToVerify.where((member) => member.isVerified != true).toList();
    }
    if (membersToVerify.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('All members are already verified.'.tr()),
          backgroundColor: AppColors.info,
        ),
      );
      return;
    }
    final validationErrors = _validateDependentMembers(
      unverifiedMembersForValidation,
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
            Text('Verifying ${membersToVerify.length} member(s)...'.tr()),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    final memberRequests =
        membersToVerify.map((member) {
          final hdfAnswers =
              member.hdf?.map((hdf) {
                final identityNoInt =
                    hdf.identityNo != null
                        ? (int.tryParse(hdf.identityNo!) ??
                            member.identityNo ??
                            0)
                        : (member.identityNo ?? 0);
                final questionNo = hdf.questionNo ?? 0;
                final value =
                    (hdf.diagnosisDesc != null && hdf.diagnosisDesc!.isNotEmpty)
                        ? 'Y'
                        : 'N';
                return request_models.HdfAnswer(
                  identityNo: identityNoInt,
                  code: questionNo,
                  value: value,
                );
              }).toList();
          return MedicalMemberRequest(
            memberType: member.memberType ?? 'EMPLOYEE',
            idTypeCode: member.idTypeCode ?? 1,
            identityNo: member.identityNo ?? 0,
            sponsorNo: member.sponsorNo ?? 0,
            idExpiry: member.idExpiry ?? '',
            birthDateG: member.birthDateG ?? '',
            birthDateH: member.birthDateH ?? '',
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
        }).toList();
    final verifySuccess = await medicalProvider.verifyMembersOnly(
      memberRequests,
      replaceExisting: false,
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
      final errorMessages = stillUnverified
          .where((m) => m.remarks != null && m.remarks!.isNotEmpty)
          .map((m) => '${m.identityNo}: ${m.remarks}')
          .join('; ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Member verification failed for: $unverifiedIds'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (errorMessages.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Details: $errorMessages',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'You cannot proceed to the next screen until all members are verified. Please edit these members and verify again.'
                    .tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 10),
        ),
      );
      return;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully verified $verifiedCount member(s).'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    }
    setState(() {});
  }
  Future<void> _downloadTemplate(BuildContext context) async {
    try {
      final ByteData data = await rootBundle.load(
        'assets/MemberUploadSheet.xlsx',
      );
      final Uint8List bytes = data.buffer.asUint8List();
      if (kIsWeb) {
        await download_helper.DownloadHelper.downloadBytes(
          bytes,
          'MemberUploadSheet.xlsx',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Template downloaded successfully'.tr()),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Template download: Please use the web version or contact support',
              ),
              backgroundColor: AppColors.info,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading template: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  Future<void> _uploadExcelFile(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) async {
    try {
      final result = await FilePicker.platform.pickFiles(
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
        if (bytes == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No file data available'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        }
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
          'classcode',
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
              const SnackBar(
                content: Text(
                  'Main sponsor ID not found. Please complete sponsor details first.',
                ),
                backgroundColor: AppColors.error,
                duration: Duration(seconds: 5),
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
                marriedStr == 'YES' ||
                marriedStr == 'Y' ||
                marriedStr == 'TRUE'.tr();
            final classStr =
                (classCol != null && classCol < row.length
                    ? row[classCol]?.toString().trim()
                    : null) ??
                '1';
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
            if (memberType == 'EMPLOYEE') {
              final employeeRelations =
                  medicalProvider.relationDDL
                      .where((item) => item.memberType == 'EMPLOYEE')
                      .toList();
              if (employeeRelations.isNotEmpty) {
                try {
                  final principalRelation = employeeRelations.firstWhere(
                    (item) => item.code == 1,
                  );
                  relationCode = principalRelation.code;
                  relationDescription = principalRelation.descEn;
                  AppLogger.d(
                    '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - EMPLOYEE type: Using PRINCIPAL (Code 1) from relationDDL, overriding Excel relation "${rowData.relation}"',
                  );
                } catch (e) {
                  final firstRelation = employeeRelations.first;
                  relationCode = firstRelation.code;
                  relationDescription = firstRelation.descEn;
                  AppLogger.d(
                    '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - EMPLOYEE type: PRINCIPAL (Code 1) not found, using first EMPLOYEE relation: Code=${firstRelation.code}, Desc="${firstRelation.descEn}"',
                  );
                }
              } else {
                relationCode = 1;
                relationDescription = 'PRINCIPAL';
                AppLogger.d(
                  '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - EMPLOYEE type: No EMPLOYEE relations in relationDDL, using Code 1 (PRINCIPAL)',
                );
              }
            } else {
              if (rowData.relation.isNotEmpty) {
                relationDescription = rowData.relation;
                relationCode = 1;
                final filteredRelations =
                    medicalProvider.relationDDL
                        .where((item) => item.memberType == memberType)
                        .toList();
                if (filteredRelations.isNotEmpty) {
                  final relationLower = rowData.relation.toLowerCase().trim();
                  AppLogger.d(
                    '🔍 [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Finding relationCode for Excel relation "$relationLower"...',
                  );
                  try {
                    final matchedItem = filteredRelations.firstWhere(
                      (item) =>
                          item.descEn.toLowerCase() == relationLower ||
                          (item.descAr != null &&
                              item.descAr!.toLowerCase() == relationLower),
                    );
                    relationCode = matchedItem.code;
                    relationDescription = matchedItem.descEn;
                    AppLogger.d(
                      '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Found relationCode=${matchedItem.code} for Excel relation "$relationLower"',
                    );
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
                      relationDescription = matchedItem.descEn;
                      AppLogger.d(
                        '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Found relationCode=${matchedItem.code} for Excel relation "$relationLower" via partial match',
                      );
                    } catch (e2) {
                      try {
                        final firstRelation = filteredRelations.first;
                        relationCode = firstRelation.code;
                        relationDescription = firstRelation.descEn;
                        AppLogger.d(
                          '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - No relationCode match found for "$relationLower", using first $memberType relation: Code=${firstRelation.code}, Desc="${firstRelation.descEn}"',
                        );
                      } catch (e3) {
                        AppLogger.d(
                          '❌ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - No $memberType relations available in relationDDL, using code=1',
                        );
                      }
                    }
                  }
                } else {
                  AppLogger.d(
                    '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - No $memberType relations found in relationDDL, using code=1',
                  );
                }
              } else {
                relationDescription = '';
                relationCode = 1;
                AppLogger.d(
                  '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Relation is empty in Excel, using default from relationDDL',
                );
                try {
                  final defaultRelation = medicalProvider.relationDDL
                      .firstWhere((item) => item.memberType == memberType);
                  relationCode = defaultRelation.code;
                  relationDescription = defaultRelation.descEn;
                  AppLogger.d(
                    '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Using default $memberType relation: Code=${defaultRelation.code}, Desc="${defaultRelation.descEn}"',
                  );
                } catch (e) {
                  AppLogger.d(
                    '❌ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - No default $memberType relation found, using code=1',
                  );
                }
              }
            }
            AppLogger.d(
              '🔍 [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Final Relation: Code=$relationCode, Desc="$relationDescription"',
            );
            String className = '';
            int classCode = 0;
            if (rowData.classStr.isNotEmpty) {
              final parsedCode = int.tryParse(rowData.classStr);
              if (parsedCode != null) {
                try {
                  final classItem = medicalProvider.classDDL.firstWhere(
                    (item) => item.classCode == parsedCode,
                  );
                  className = classItem.className;
                  classCode = classItem.classCode;
                  AppLogger.d(
                    '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Found class by classCode: $classCode -> $className',
                  );
                } catch (e) {
                  AppLogger.d(
                    '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Class not found for classCode: $parsedCode',
                  );
                }
              }
              if (className.isEmpty) {
                final classStrLower = rowData.classStr.toLowerCase().trim();
                final classStrWords = classStrLower.split(RegExp(r'[\s\-_]+'));
                try {
                  final classItem = medicalProvider.classDDL.firstWhere(
                    (item) =>
                        item.displayName.toLowerCase().trim() ==
                            classStrLower ||
                        item.className.toLowerCase().trim() == classStrLower,
                  );
                  className = classItem.className;
                  classCode = classItem.classCode;
                  AppLogger.d(
                    '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Found class by exact name match: "${rowData.classStr}" -> $classCode ($className)',
                  );
                } catch (e) {
                  try {
                    final classItem = medicalProvider.classDDL.firstWhere(
                      (item) =>
                          item.displayName.toLowerCase().contains(
                            classStrLower,
                          ) ||
                          item.className.toLowerCase().contains(
                            classStrLower,
                          ) ||
                          classStrLower.contains(
                            item.displayName.toLowerCase().trim(),
                          ) ||
                          classStrLower.contains(
                            item.className.toLowerCase().trim(),
                          ),
                    );
                    className = classItem.className;
                    classCode = classItem.classCode;
                    AppLogger.d(
                      '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Found class by contains match: "${rowData.classStr}" -> $classCode ($className)',
                    );
                  } catch (e2) {
                    try {
                      final classItem = medicalProvider.classDDL.firstWhere((
                        item,
                      ) {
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
                      AppLogger.d(
                        '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Found class by word match: "${rowData.classStr}" -> $classCode ($className)',
                      );
                    } catch (e3) {
                      AppLogger.d(
                        '❌ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Class not found by any method: "${rowData.classStr}"',
                      );
                      if (medicalProvider.classDDL.isNotEmpty) {
                        AppLogger.d(
                          '🔍 [MEMBER_EXCEL] Available classes (first 10): ${medicalProvider.classDDL.take(10).map((c) => '${c.classCode}: "${c.displayName}" / "${c.className}"').join(", ")}',
                        );
                      } else {
                        AppLogger.d('⚠️ [MEMBER_EXCEL] classDDL is empty!');
                      }
                    }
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
            AppLogger.d(
              '🔍 [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Final Class: Code=$classCode, Name="$className"',
            );
            String? birthDateG;
            String? birthDateH;
            if (rowData.dobStr.trim().isNotEmpty) {
              AppLogger.d(
                '🔍 [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - DOB (Hijri): "${rowData.dobStr}"',
              );
              try {
                birthDateH = DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(
                  rowData.dobStr.trim(),
                );
                if (birthDateH == null) {
                  AppLogger.d(
                    '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Hijri DOB parsing failed, setting to null',
                  );
                  birthDateG = null;
                  birthDateH = null;
                } else {
                  AppLogger.d(
                    '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Valid Hijri DOB: ${rowData.dobStr} -> $birthDateH',
                  );
                  birthDateG = null;
                }
              } catch (e) {
                AppLogger.d(
                  '⚠️ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Error parsing Hijri DOB: $e, setting to null',
                );
                birthDateG = null;
                birthDateH = null;
              }
            } else {
              AppLogger.d(
                '🔍 [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - DOB is empty, setting to null',
              );
              birthDateG = null;
              birthDateH = null;
            }
            birthDateG = null;
            final birthDateGFinal = '';
            final birthDateHFinal =
                (birthDateH == null || birthDateH.isEmpty) ? '' : birthDateH;
            final identityNoStr = rowData.identityNo.toString();
            if (identityNoStr.startsWith('1')) {
              if (birthDateHFinal.isEmpty) {
                final errorMsg =
                    'Row ${rowData.rowIndex}: Date of birth is required for identity number starting with 1';
                AppLogger.d('❌ [MEMBER_EXCEL] $errorMsg');
                validationErrors.add(errorMsg);
                continue;
              }
            }
            List<request_models.HdfAnswer>? hdfAnswers;
            final finalSponsorNo = rowData.sponsorNo;
            final memberRequest = MedicalMemberRequest(
              memberType: memberType,
              idTypeCode: 1,
              identityNo: rowData.identityNo,
              sponsorNo: finalSponsorNo,
              idExpiry: '',
              birthDateG: birthDateGFinal,
              birthDateH: birthDateHFinal,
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
            AppLogger.d(
              '✅ [MEMBER_EXCEL] PASS 2 - Row ${rowData.rowIndex} - Member created successfully:',
            );
            AppLogger.d('   Identity No: ${memberRequest.identityNo}');
            AppLogger.d('   Sponsor No: ${memberRequest.sponsorNo}');
            AppLogger.d(
              '   Member Type: ${memberRequest.memberType} ($derivationReason)',
            );
            AppLogger.d(
              '   Relation: "${memberRequest.relation}" (Code: ${memberRequest.relationCode})',
            );
            AppLogger.d('   Class Code: ${memberRequest.classCode}');
            AppLogger.d('   Class Name: ${memberRequest.className}');
            AppLogger.d('   Married: ${memberRequest.maritalStatus}');
            AppLogger.d('   Mobile: ${memberRequest.mobileNo}');
            AppLogger.d('   DOB (Hijri): ${memberRequest.birthDateH}');
            members.add(memberRequest);
          } catch (e, stackTrace) {
            AppLogger.d(
              '❌ [MEMBER_EXCEL] PASS 2 - Error processing row ${rowData.rowIndex}: $e',
            );
            AppLogger.d('❌ [MEMBER_EXCEL] PASS 2 - Stack trace: $stackTrace');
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
          AppLogger.d('❌ [MEMBER_EXCEL] Validation errors found:');
          for (final error in validationErrors) {
            AppLogger.d('   - $error');
          }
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
          AppLogger.d('❌ [MEMBER_EXCEL] $errorMsg');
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
          '✅ [MEMBER_EXCEL] Found $employeeCount employee(s) in the upload',
        );
        AppLogger.d(
          '🔍 [MEMBER_EXCEL] Extracted ${members.length} members from Excel',
        );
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
        AppLogger.d(
          '🔍 [MEMBER_EXCEL] Found ${existingMembersMap.length} existing member(s) to merge with',
        );
        final updatedMemberIds = <int>{};
        for (final memberRequest in members) {
          final hdfAnswers =
              memberRequest.hdf?.map((hdf) {
                return HdfAnswer(
                  identityNo: hdf.identityNo.toString(),
                  questionNo: hdf.code,
                  diagnosisDesc:
                      hdf.value == 'Y' || hdf.value == 'True'
                          ? hdf.value
                          : null,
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
                  memberRequest.idExpiry.isEmpty
                      ? null
                      : memberRequest.idExpiry,
              birthDateG:
                  memberRequest.birthDateG.isEmpty
                      ? null
                      : memberRequest.birthDateG,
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
            AppLogger.d(
              '✅ [MEMBER_EXCEL] Updated existing member (IdentityNo: $identityNo) with Excel data',
            );
          } else {
            final newMember = Member(
              memberType: memberRequest.memberType,
              idTypeCode: memberRequest.idTypeCode,
              identityNo: identityNo,
              sponsorNo: memberRequest.sponsorNo,
              idExpiry:
                  memberRequest.idExpiry.isEmpty
                      ? null
                      : memberRequest.idExpiry,
              birthDateG:
                  memberRequest.birthDateG.isEmpty
                      ? null
                      : memberRequest.birthDateG,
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
                  memberRequest.mobileNo.isEmpty
                      ? null
                      : memberRequest.mobileNo,
              buildingNo: memberRequest.buildingNo,
              street:
                  memberRequest.street.isEmpty ? null : memberRequest.street,
              district:
                  memberRequest.district.isEmpty
                      ? null
                      : memberRequest.district,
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
            AppLogger.d(
              '✅ [MEMBER_EXCEL] Added new member (IdentityNo: $identityNo) from Excel',
            );
          }
        }
        final preservedCount =
            existingMembersMap.length - updatedMemberIds.length;
        if (preservedCount > 0) {
          AppLogger.d(
            '✅ [MEMBER_EXCEL] Preserved $preservedCount existing member(s) not in Excel upload',
          );
        }
        final newMembersCount =
            members.length -
            updatedMemberIds.length +
            (members.length - existingMembersMap.length);
        final updatedCount = updatedMemberIds.length;
        AppLogger.d(
          '✅ [MEMBER_EXCEL] Successfully processed ${members.length} member(s) from Excel ($updatedCount updated, ${newMembersCount > 0 ? newMembersCount : 0} new)',
        );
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading Excel file: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      AppLogger.d('❌ [MEMBER_EXCEL] Error: $e');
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
    for (final searchName in possibleNames) {
      for (final headerKey in headerMap.keys) {
        if (headerKey.contains(searchName) || searchName.contains(headerKey)) {
          AppLogger.d(
            '✅ [MEMBER_EXCEL] Found fuzzy match: header "$headerKey" matches search "$searchName" at index ${headerMap[headerKey]}',
          );
          return headerMap[headerKey];
        }
      }
    }
    return null;
  }
  Future<void> _uploadTemplate(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.single;
        String content;
        if (kIsWeb) {
          if (file.bytes != null) {
            content = utf8.decode(file.bytes!);
          } else {
            throw Exception('File bytes not available');
          }
        } else {
          if (file.path != null) {
            final fileObj = File(file.path!);
            content = await fileObj.readAsString();
          } else {
            throw Exception('File path not available');
          }
        }
        final lines = content.split('\n');
        if (lines.length < 2) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Invalid CSV file format'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        }
        final members = <MedicalMemberRequest>[];
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;
          final fields = line.split(',');
          if (fields.length >= 7) {
            final identityNo = int.tryParse(fields[0].trim()) ?? 0;
            final classCode = int.tryParse(fields[5].trim()) ?? 1;
            String className = '';
            if (classCode > 0) {
              try {
                final classItem = medicalProvider.classDDL.firstWhere(
                  (item) => item.classCode == classCode,
                );
                className = classItem.className;
              } catch (e) {
                AppLogger.d(
                  '⚠️ [MEMBER_CSV] Class not found for classCode: $classCode',
                );
              }
            }
            String birthDateG = '';
            String birthDateH = '';
            final existingMember = medicalProvider.memberList.firstWhere(
              (member) => member.identityNo == identityNo,
              orElse: () => Member(),
            );
            if (existingMember.identityNo != null) {
              birthDateH =
                  (existingMember.birthDateH == null ||
                          existingMember.birthDateH!.isEmpty)
                      ? ''
                      : existingMember.birthDateH!;
            }
            bool hasExistingRelation =
                existingMember.identityNo != null &&
                existingMember.relation != null &&
                existingMember.relation!.isNotEmpty &&
                existingMember.relationCode != null &&
                existingMember.relationCode! > 0;
            String relation;
            int relationCode;
            if (hasExistingRelation) {
              relation = existingMember.relation!;
              relationCode = existingMember.relationCode!;
              AppLogger.d(
                '✅ [MEMBER_CSV] Preserving existing relation for member $identityNo: Code=$relationCode, Desc="$relation"',
              );
            } else {
              relation = fields[3].trim();
              relationCode = 1;
              AppLogger.d(
                '🔍 [MEMBER_CSV] Using relation from CSV for member $identityNo: "$relation"',
              );
            }
            List<request_models.HdfAnswer>? hdfAnswers;
            if (existingMember.hdf != null && existingMember.hdf!.isNotEmpty) {
              hdfAnswers =
                  existingMember.hdf!.map((hdf) {
                    final identityNoInt =
                        hdf.identityNo != null
                            ? (int.tryParse(hdf.identityNo!) ?? identityNo)
                            : identityNo;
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
              hdfAnswers = null;
            }
            final memberRequest = MedicalMemberRequest(
              memberType: fields[2].trim(),
              idTypeCode: 1,
              identityNo: identityNo,
              sponsorNo: int.tryParse(fields[1].trim()) ?? 0,
              idExpiry: existingMember.idExpiry ?? '',
              birthDateG: birthDateG,
              birthDateH: birthDateH,
              name: existingMember.name ?? 'Member ${fields[0].trim()}',
              className: className,
              classCode: classCode,
              relation: relation,
              relationCode: relationCode,
              genderCode: existingMember.genderCode ?? 1,
              nationalityCode: existingMember.nationalityCode ?? 1,
              occupationCode: existingMember.occupationCode ?? 1,
              maritalStatusCode:
                  fields[4].trim().toUpperCase() == 'YES' ? 1 : 0,
              mobileNo:
                  fields[6].trim().isNotEmpty
                      ? fields[6].trim()
                      : (existingMember.mobileNo ?? ''),
              buildingNo: existingMember.buildingNo ?? 0,
              street: existingMember.street ?? '',
              district: existingMember.district ?? '',
              cityCode: existingMember.cityCode ?? 0,
              zipCode: existingMember.zipCode ?? 0,
              unitNo: existingMember.unitNo ?? 0,
              additionalNo: existingMember.additionalNo ?? 0,
              weight: existingMember.weight?.toInt() ?? 0,
              height: existingMember.height?.toInt() ?? 0,
              isVerified: false,
              maritalStatus:
                  fields[4].trim().toUpperCase() == 'YES'
                      ? 'Married'
                      : 'Single',
              hdf: hdfAnswers,
            );
            members.add(memberRequest);
          }
        }
        if (members.isNotEmpty) {
          for (final memberRequest in members) {
            final member = Member(
              memberType: memberRequest.memberType,
              idTypeCode: memberRequest.idTypeCode,
              identityNo: memberRequest.identityNo,
              sponsorNo: memberRequest.sponsorNo,
              idExpiry: memberRequest.idExpiry,
              birthDateG: memberRequest.birthDateG,
              birthDateH: memberRequest.birthDateH,
              name: memberRequest.name,
              className: memberRequest.className,
              classCode: memberRequest.classCode,
              relation: memberRequest.relation,
              relationCode: memberRequest.relationCode,
              genderCode: memberRequest.genderCode,
              nationalityCode: memberRequest.nationalityCode,
              occupationCode: memberRequest.occupationCode,
              maritalStatusCode: memberRequest.maritalStatusCode,
              mobileNo: memberRequest.mobileNo,
              buildingNo: memberRequest.buildingNo,
              street: memberRequest.street,
              district: memberRequest.district,
              cityCode: memberRequest.cityCode,
              zipCode: memberRequest.zipCode,
              unitNo: memberRequest.unitNo,
              additionalNo: memberRequest.additionalNo,
              weight: memberRequest.weight.toDouble(),
              height: memberRequest.height.toDouble(),
              isVerified: false,
              remarks: null,
              maritalStatus: memberRequest.maritalStatus,
              hdf:
                  memberRequest.hdf?.map((hdfItem) {
                    return HdfAnswer(
                      identityNo: hdfItem.identityNo.toString(),
                      questionNo: hdfItem.code,
                      diagnosisDesc:
                          hdfItem.value == 'Y' || hdfItem.value == 'True'
                              ? hdfItem.value
                              : null,
                      otherNotes: null,
                    );
                  }).toList(),
            );
            medicalProvider.addMember(member);
          }
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Successfully added ${members.length} member(s) to list. Verification will be done later.',
                ),
                backgroundColor: AppColors.success,
              ),
            );
            setState(() {});
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No valid members found in file'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading file: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  String? _validateMembersBeforeNavigation(MedicalProvider medicalProvider) {
    final dependents =
        medicalProvider.memberList
            .where((member) => member.memberType == 'DEPENDENT')
            .toList();
    if (dependents.isEmpty) {
      return null;
    }
    final employees =
        medicalProvider.memberList
            .where(
              (member) =>
                  member.memberType == 'EMPLOYEE' && member.identityNo != null,
            )
            .toList();
    if (employees.isEmpty) {
      return 'Cannot proceed: Dependent members require at least one employee in the member list. Please add an employee before proceeding.'
          .tr();
    }
    return null;
  }
  Future<void> _handleNext() async {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (medicalProvider.quotationId == null ||
        medicalProvider.quotationId == 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Basic quote save is required. Please go back to company details and save the quote first.',
            ),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 5),
          ),
        );
      }
      return;
    }
    if (medicalProvider.memberList.isEmpty) {
      if (_memberIdController.text.isNotEmpty ||
          _mobileController.text.isNotEmpty ||
          _dobController.text.isNotEmpty ||
          _selectedClassCode != null ||
          _selectedRelationCode != null) {
        setState(() {
          _hasAttemptedValidation = true;
        });
        if (!_formKey.currentState!.validate()) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Please complete all required fields before proceeding.',
              ),
              backgroundColor: AppColors.warning,
            ),
          );
          return;
        }
      } else {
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
    }
    final unverifiedMembers =
        medicalProvider.memberList
            .where((member) => member.isVerified != true)
            .toList();
    if (unverifiedMembers.isNotEmpty) {
      final unverifiedCount = unverifiedMembers.length;
      final unverifiedIds = unverifiedMembers
          .map((m) => m.identityNo?.toString() ?? 'N/A')
          .join(', ');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Please verify all members before proceeding.'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$unverifiedCount member(s) are not verified: $unverifiedIds'
                      .tr(),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please click "Verify All" to verify all members.'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 8),
          ),
        );
      }
      return;
    }
    final navigationValidationError = _validateMembersBeforeNavigation(
      medicalProvider,
    );
    if (navigationValidationError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(navigationValidationError),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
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
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Text('Saving members...'.tr()),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    final saveSuccess = await medicalProvider.saveMembersOnly();
    if (!mounted) return;
    if (!saveSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (medicalProvider.error?.trim().isEmpty ?? true)
                ? 'Failed to save members'
                : medicalProvider.error!,
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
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
    final editMobileController = TextEditingController(
      text: member.mobileNo ?? '',
    );
    final editDobController = TextEditingController(
      text:
          member.birthDateH != null
              ? (DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
                    member.birthDateH,
                  ) ??
                  member.birthDateH ??
                  '')
              : '',
    );
    String editMemberType = member.memberType ?? 'EMPLOYEE';
    int? editSelectedClassCode = member.classCode;
    int? editSelectedRelationCode = member.relationCode;
    int? editSelectedEmployeeSponsorId;
    bool editIsMarried = member.maritalStatusCode == 1;
    bool editIsDobFieldVisible = editMemberIdController.text.trim().startsWith(
      '1',
    );
    if (editMemberType == 'DEPENDENT' && member.sponsorNo != null) {
      final employees =
          medicalProvider.memberList
              .where(
                (m) =>
                    m.memberType == 'EMPLOYEE' &&
                    m.identityNo == member.sponsorNo,
              )
              .toList();
      if (employees.isNotEmpty) {
        editSelectedEmployeeSponsorId = member.sponsorNo;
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
                                    final shouldShowDob = trimmedValue
                                        .startsWith('1');
                                    if (editIsDobFieldVisible !=
                                        shouldShowDob) {
                                      setModalState(() {
                                        editIsDobFieldVisible = shouldShowDob;
                                      });
                                    }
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
                                      _DdMmYyyyInputFormatter(FocusNode()),
                                    ],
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
                                      if (editSelectedEmployeeSponsorId !=
                                          null) {
                                        final selectedEmployeeExists = employees
                                            .any(
                                              (employee) =>
                                                  employee.identityNo ==
                                                  editSelectedEmployeeSponsorId,
                                            );
                                        if (!selectedEmployeeExists) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                                setModalState(() {
                                                  editSelectedEmployeeSponsorId =
                                                      null;
                                                });
                                              });
                                        }
                                      }
                                      return MedicalBottomSheetDropdown<Member>(
                                        items: employees,
                                        selectedValue:
                                            editSelectedEmployeeSponsorId
                                                ?.toString(),
                                        label: 'Employee Sponsor'.tr(),
                                        hint:
                                            employees.isEmpty
                                                ? 'No employees found'.tr()
                                                : 'Select employee'.tr(),
                                        getCode:
                                            (member) =>
                                                member.identityNo?.toString() ??
                                                '',
                                        getDisplayText: (member, language) {
                                          final name = member.name ?? 'N/A';
                                          final id =
                                              member.identityNo?.toString() ??
                                              '';
                                          return '$id - $name';
                                        },
                                        onChanged: (value) {
                                          if (value != null) {
                                            final identityNo = int.tryParse(
                                              value,
                                            );
                                            if (identityNo != null) {
                                              setModalState(() {
                                                editSelectedEmployeeSponsorId =
                                                    identityNo;
                                              });
                                            }
                                          }
                                        },
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                MedicalBottomSheetDropdown<ClassItem>(
                                  items: medicalProvider.classDDL,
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
                                                      'DEPENDENT' &&
                                                  editSelectedEmployeeSponsorId ==
                                                      null) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Please select employee sponsor'
                                                          .tr(),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.error,
                                                  ),
                                                );
                                                return;
                                              }
                                              String className = '';
                                              try {
                                                final classItem = medicalProvider
                                                    .classDDL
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
                                                final employeeRelations =
                                                    medicalProvider.relationDDL
                                                        .where(
                                                          (item) =>
                                                              item.memberType ==
                                                              'EMPLOYEE',
                                                        )
                                                        .toList();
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
                                                    final firstRelation =
                                                        employeeRelations.first;
                                                    relationCode =
                                                        firstRelation.code;
                                                    relationDescription =
                                                        firstRelation.descEn;
                                                  }
                                                } else {
                                                  relationCode = 1;
                                                  relationDescription =
                                                      'PRINCIPAL';
                                                }
                                              }
                                              String? birthDateH;
                                              if (editDobController
                                                  .text
                                                  .isNotEmpty) {
                                                birthDateH =
                                                    DateConversionUtils.parseHijriDDMMYYYYToYYYYMMDD(
                                                      editDobController.text
                                                          .trim(),
                                                    );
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
                                                        ? editSelectedEmployeeSponsorId
                                                        : (int.tryParse(
                                                              medicalProvider
                                                                      .sponsorNo ??
                                                                  '0',
                                                            ) ??
                                                            0),
                                                idExpiry: member.idExpiry,
                                                birthDateG: member.birthDateG,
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
                                                  null) {
                                                if (oldIdentityNo != null) {
                                                  medicalProvider
                                                      .updateMemberByIdentityNo(
                                                        oldIdentityNo,
                                                        updatedMember,
                                                      );
                                                } else {
                                                  AppLogger.d(
                                                    '⚠️ [EDIT_MEMBER] Cannot update member: old identityNo is null',
                                                  );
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
                                                final verifySuccess =
                                                    await medicalProvider
                                                        .verifyMembersOnly(
                                                          [memberRequest],
                                                          replaceExisting:
                                                              false,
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
  void _clearSelectedEmployeeIfRemoved(
    int removedIdentityNo,
    MedicalProvider medicalProvider,
  ) {
    if (_selectedEmployeeSponsorId == removedIdentityNo) {
      setState(() {
        _selectedEmployeeSponsorId = null;
        _sponsorIdController.clear();
      });
      AppLogger.d(
        '✅ [DELETE_MEMBER] Cleared selected employee sponsor ID ($removedIdentityNo) because employee was removed',
      );
    }
  }
  void _showDeleteMemberDialog(
    BuildContext context,
    Member member,
    int index,
    MedicalProvider medicalProvider,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    final memberName = member.name ?? 'Member ${index + 1}';
    final memberId = member.identityNo?.toString() ?? 'N/A';
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Member'.tr(),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete "$memberName" (ID: $memberId)? This action cannot be undone.'
                .tr(),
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
              onPressed: () async {
                if (medicalProvider.quotationId == null &&
                    (medicalProvider.endorsementNo == null ||
                        medicalProvider.endorsementPolicyNo == null)) {
                  Navigator.of(context).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Missing required information. Please ensure quotation or endorsement details are available.'
                              .tr(),
                        ),
                        backgroundColor: AppColors.error,
                        duration: const Duration(seconds: 3),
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
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text('Deleting member...'.tr()),
                        ],
                      ),
                      duration: const Duration(hours: 1),
                    ),
                  );
                }
                final success = await medicalProvider.removeMemberWithApi(
                  index: index,
                  regNo: medicalProvider.regNo?.toString(),
                  policyNo: medicalProvider.endorsementPolicyNo,
                  endorsementNo: medicalProvider.endorsementNo,
                  deleteType: 'Single',
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                }
                if (success) {
                  Navigator.of(context).pop();
                  final removedIdentityNo = member.identityNo;
                  if (removedIdentityNo != null &&
                      member.memberType == 'EMPLOYEE') {
                    _clearSelectedEmployeeIfRemoved(
                      removedIdentityNo,
                      medicalProvider,
                    );
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Member "$memberName" deleted successfully'.tr(),
                        ),
                        backgroundColor: AppColors.success,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                } else {
                  final errorMessage =
                      medicalProvider.error ??
                      'Failed to delete member. Please try again.'.tr();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(errorMessage),
                        backgroundColor: AppColors.error,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text('Delete'.tr()),
            ),
          ],
        );
      },
    );
  }
  void _showDeleteAllMembersDialog(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final memberCount = medicalProvider.memberList.length;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete All Members?'.tr(),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete all $memberCount members? This action cannot be undone.'
                .tr(),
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
              onPressed: () async {
                if (medicalProvider.quotationId == null &&
                    (medicalProvider.endorsementNo == null ||
                        medicalProvider.endorsementPolicyNo == null)) {
                  Navigator.of(context).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Missing required information. Please ensure quotation or endorsement details are available.'
                              .tr(),
                        ),
                        backgroundColor: AppColors.error,
                        duration: const Duration(seconds: 3),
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
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text('Deleting all members...'.tr()),
                        ],
                      ),
                      duration: const Duration(hours: 1),
                    ),
                  );
                }
                final success = await medicalProvider.removeAllMembersWithApi(
                  regNo: medicalProvider.regNo?.toString(),
                  policyNo: medicalProvider.endorsementPolicyNo,
                  endorsementNo: medicalProvider.endorsementNo,
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                }
                if (success) {
                  Navigator.of(context).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('All members deleted successfully'.tr()),
                        backgroundColor: AppColors.success,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                } else {
                  final errorMessage =
                      medicalProvider.error ??
                      'Failed to delete all members. Please try again.'.tr();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(errorMessage),
                        backgroundColor: AppColors.error,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text('Delete All'.tr()),
            ),
          ],
        );
      },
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
                _saveAllMembersAndNavigate(
                  context,
                  medicalProvider,
                  navigateToHealthDeclaration: false,
                );
              },
              child: Text(
                'No'.tr(),
                style: TextStyle(color: AppColors.warning),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _saveAllMembersAndNavigate(
                  context,
                  medicalProvider,
                  navigateToHealthDeclaration: true,
                );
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
  Future<void> _saveAllMembersAndNavigate(
    BuildContext context,
    MedicalProvider medicalProvider, {
    bool navigateToHealthDeclaration = true,
  }) async {
    if (!navigateToHealthDeclaration) {
      medicalProvider.setHasHdfBeenFilled(false);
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
                Text('Loading premium details...'.tr()),
              ],
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      await medicalProvider.loadPremiumDetailsWithRetry(
        previousPremium:
            medicalProvider.premiumDetails?.premiumDetails?.totalPremium ?? 0.0,
        maxRetries: 3,
      );
      if (!mounted) return;
      NavigationHelper.safeGo(
        '/medical-quotation',
        context: context,
        isMounted: () => mounted,
      );
    } else {
      if (!mounted) return;
      NavigationHelper.safePush(
        '/medical-health-declaration',
        context: context,
        isMounted: () => mounted,
      );
    }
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
                NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/medical-company-details',
                );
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
                        fallbackRoute: '/medical-company-details',
                      ),
                ),
                title: Text('Member Details'.tr()),
                actions: [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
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
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                },
                                icon: const Icon(Icons.add),
                                label: Text('Add New Member'.tr()),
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
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildMemberTypeSelection(medicalProvider),
                            const SizedBox(height: 24),
                            _buildAddMemberForm(medicalProvider),
                            const SizedBox(height: 24),
                            if (medicalProvider.memberList.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(32),
                                child: Text(
                                  'No members added yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            else ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Added Members (${medicalProvider.memberList.length})',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      _showDeleteAllMembersDialog(
                                        context,
                                        medicalProvider,
                                      );
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.delete,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Delete All'.tr(),
                                          style: TextStyle(
                                            color: AppColors.error,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ...medicalProvider.memberList.asMap().entries.map(
                                (entry) {
                                  final index = entry.key;
                                  final member = entry.value;
                                  return _buildMemberCard(
                                    member,
                                    index,
                                    medicalProvider,
                                  );
                                },
                              ),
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
                                      borderRadius: BorderRadius.circular(12),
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
          _selectedRelationCode = null;
          _selectedEmployeeSponsorId = null;
          _sponsorIdController.clear();
        });
        medicalProvider.setMemberType(_selectedMemberType);
      },
    );
  }
  Widget _buildAddMemberForm(MedicalProvider medicalProvider) {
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
                'Add $_selectedMemberType',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _memberIdController,
                focusNode: _memberIdFocusNode,
                decoration: InputDecoration(
                  labelText: 'Member ID'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.badge),
                ),
                keyboardType: TextInputType.number,
                maxLength: 10,
                onTap: () {
                  _memberIdFocusNode.requestFocus();
                },
                enableInteractiveSelection: true,
                showCursor: true,
                onChanged: (value) {
                  final trimmedValue = value.trim();
                  final shouldShowDob = trimmedValue.startsWith('1');
                  if (_isDobFieldVisible != shouldShowDob) {
                    setState(() {
                      _isDobFieldVisible = shouldShowDob;
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter member ID'.tr();
                  }
                  final trimmedValue = value.trim();
                  if (!RegExp(r'^\d+$').hasMatch(trimmedValue)) {
                    return 'Member ID must contain only digits'.tr();
                  }
                  if (trimmedValue.length != 10) {
                    return 'Member ID must be exactly 10 digits'.tr();
                  }
                  if (!trimmedValue.startsWith('1') &&
                      !trimmedValue.startsWith('2') &&
                      !trimmedValue.startsWith('3') &&
                      !trimmedValue.startsWith('4')) {
                    return 'Member ID must start with 1, 2, 3, or 4'.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_isDobFieldVisible) ...[
                TextFormField(
                  key: const ValueKey('dob_field'),
                  controller: _dobController,
                  focusNode: _dobFocusNode,
                  decoration: InputDecoration(
                    labelText: 'Date of Birth (Hijri - DD/MM/YYYY)'.tr(),
                    hintText: 'DD/MM/YYYY (Hijri)'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [_DdMmYyyyInputFormatter(_dobFocusNode)],
                  onTap: () {
                    _dobFocusNode.requestFocus();
                  },
                  onChanged: (value) {
                    if (!_dobFocusNode.hasFocus) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (_dobFocusNode.canRequestFocus) {
                          _dobFocusNode.requestFocus();
                        }
                      });
                    }
                  },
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
                  label: 'Relation',
                  hint: 'Select relation'.tr(),
                  errorText:
                      _hasAttemptedValidation && _selectedRelationCode == null
                          ? 'Please select relation'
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
                if (_selectedMemberType == 'DEPENDENT') ...[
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
                      if (_selectedEmployeeSponsorId != null) {
                        final selectedEmployeeExists = employees.any(
                          (employee) =>
                              employee.identityNo == _selectedEmployeeSponsorId,
                        );
                        if (!selectedEmployeeExists) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _selectedEmployeeSponsorId = null;
                                _sponsorIdController.clear();
                              });
                            }
                          });
                        }
                      }
                      return MedicalBottomSheetDropdown<Member>(
                        items: employees,
                        selectedValue: _selectedEmployeeSponsorId?.toString(),
                        label: 'Sponsor ID (Select Employee)'.tr(),
                        hint:
                            employees.isEmpty
                                ? 'No employees found. Add an Employee first.'
                                    .tr()
                                : 'Select employee'.tr(),
                        errorText:
                            _hasAttemptedValidation &&
                                    _selectedEmployeeSponsorId == null
                                ? 'Please select an employee'.tr()
                                : null,
                        isLoading: false,
                        isEnabled: employees.isNotEmpty,
                        getCode:
                            (member) => member.identityNo?.toString() ?? '',
                        getDisplayText: (member, language) {
                          final name = member.name ?? 'Unknown';
                          final id = member.identityNo?.toString() ?? '';
                          return '$name (ID: $id)';
                        },
                        onChanged: (value) {
                          if (value != null) {
                            final identityNo = int.tryParse(value);
                            if (identityNo != null) {
                              setState(() {
                                _selectedEmployeeSponsorId = identityNo;
                                _sponsorIdController.text = value;
                              });
                            }
                          }
                        },
                      );
                    },
                  ),
                ] else ...[
                  TextFormField(
                    controller: _sponsorIdController,
                    focusNode: _sponsorIdFocusNode,
                    decoration: InputDecoration(
                      labelText: 'Sponsor ID'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.person),
                    ),
                    keyboardType: TextInputType.number,
                    onTap: () {
                      _sponsorIdFocusNode.requestFocus();
                    },
                    enableInteractiveSelection: true,
                    showCursor: true,
                    validator: (value) {
                      if (value != null && value.trim().isNotEmpty) {
                        final trimmedValue = value.trim();
                        if (trimmedValue.length != 10 ||
                            int.tryParse(trimmedValue) == null) {
                          return 'Sponsor ID must be exactly 10 digits'.tr();
                        }
                      }
                      return null;
                    },
                  ),
                ],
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
                items: medicalProvider.classDDL,
                selectedValue: _selectedClassCode?.toString(),
                label: 'Insurance Class'.tr(),
                hint: 'Select insurance class',
                errorText:
                    _hasAttemptedValidation && _selectedClassCode == null
                        ? 'Please select insurance class'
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
                focusNode: _mobileFocusNode,
                decoration: InputDecoration(
                  labelText: 'Mobile Number'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                maxLength: 10,
                onTap: () {
                  _mobileFocusNode.requestFocus();
                },
                enableInteractiveSelection: true,
                showCursor: true,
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
              SizedBox(height: 24),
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
    return DragTarget<Map<String, dynamic>>(
      onWillAcceptWithDetails: (data) => true,
      onAcceptWithDetails: (data) {
        if (kIsWeb && data.data.containsKey('file')) {
          _handleFileDrop(context, medicalProvider, data.data['file']);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isDragging = candidateData.isNotEmpty;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color:
                isDragging
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.surface,
            border: Border.all(
              color: isDragging ? AppColors.primary : AppColors.border,
              width: 2,
              style: BorderStyle.solid,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_upload,
                size: 48,
                color: isDragging ? AppColors.primary : AppColors.textSecondary,
              ),
              SizedBox(height: 16),
              Text(
                'Drag and drop Excel file here'.tr(),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color:
                      isDragging ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'or'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed:
                    medicalProvider.isLoading
                        ? null
                        : () => _uploadExcelFile(context, medicalProvider),
                icon: const Icon(Icons.file_upload),
                label: Text('Choose File'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Supports .xlsx and .xls files only'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        );
      },
    );
  }
  void _handleFileDrop(
    BuildContext context,
    MedicalProvider medicalProvider,
    dynamic file,
  ) {
    _uploadExcelFile(context, medicalProvider);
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
                      onPressed: () {
                        _showDeleteMemberDialog(
                          context,
                          member,
                          index,
                          medicalProvider,
                        );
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
            if (isVerified &&
                member.remarks != null &&
                member.remarks != 'null' &&
                member.remarks!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.success,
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
                              color: AppColors.success,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            member.remarks!,
                            style: TextStyle(
                              color: AppColors.success,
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
            if (!isVerified) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: AppColors.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.remarks != null &&
                                    member.remarks != 'null' &&
                                    member.remarks!.isNotEmpty
                                ? 'Remarks'.tr()
                                : 'Verification Failed'.tr(),
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            member.remarks != null &&
                                    member.remarks != 'null' &&
                                    member.remarks!.isNotEmpty
                                ? member.remarks!
                                : 'Please edit this because this is not verified'
                                    .tr(),
                            style: TextStyle(
                              color: AppColors.error,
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
          ],
        ),
      ),
    );
  }
  Widget _buildMemberDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
  String _getGenderName(int? genderCode) {
    if (genderCode == null) return 'N/A'.tr();
    switch (genderCode) {
      case 1:
        return 'Male'.tr();
      case 2:
        return 'Female'.tr();
      default:
        return 'N/A'.tr();
    }
  }
  String _getNationalityName(
    int? nationalityCode,
    LanguageProvider languageProvider,
  ) {
    if (nationalityCode == null) return 'N/A'.tr();
    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final nationalityList = medicalProvider.nationalities;
      if (nationalityList.isEmpty) {
        AppLogger.d(
          '⚠️ [NATIONALITY] Nationality list is empty. Data may not be loaded.',
        );
        return nationalityCode.toString();
      }
      final codeString = nationalityCode.toString();
      try {
        final nationality = nationalityList.firstWhere(
          (item) => item.natCode?.toString() == codeString,
        );
        if (languageProvider.isArabic) {
          if (nationality.natNameAr != null &&
              nationality.natNameAr!.isNotEmpty) {
            return nationality.natNameAr!;
          }
          if (nationality.natNameEn != null &&
              nationality.natNameEn!.isNotEmpty) {
            return nationality.natNameEn!;
          }
        } else {
          if (nationality.natNameEn != null &&
              nationality.natNameEn!.isNotEmpty) {
            return nationality.natNameEn!;
          }
        }
        return nationalityCode.toString();
      } catch (e) {
        AppLogger.d(
          '⚠️ [NATIONALITY] Nationality code $nationalityCode not found in list',
        );
        return nationalityCode.toString();
      }
    } catch (e) {
      AppLogger.d(
        '❌ [NATIONALITY] Error getting nationality name for code $nationalityCode: $e',
      );
      return nationalityCode.toString();
    }
  }
  String _getOccupationName(
    int? occupationCode,
    LanguageProvider languageProvider,
  ) {
    if (occupationCode == null) return 'N/A'.tr();
    try {
      final medicalProvider = Provider.of<MedicalProvider>(
        context,
        listen: false,
      );
      final occupationList = medicalProvider.occupations;
      if (occupationList.isEmpty) {
        AppLogger.d(
          '⚠️ [OCCUPATION] Occupation list is empty. Data may not be loaded.',
        );
        return occupationCode.toString();
      }
      final codeString = occupationCode.toString();
      try {
        final occupation = occupationList.firstWhere(
          (item) => item.occuCode == codeString,
        );
        if (occupation.occupationDesc.isNotEmpty) {
          return occupation.occupationDesc;
        }
        return occupationCode.toString();
      } catch (e) {
        AppLogger.d(
          '⚠️ [OCCUPATION] Occupation code $occupationCode not found in list',
        );
        return occupationCode.toString();
      }
    } catch (e) {
      AppLogger.d(
        '❌ [OCCUPATION] Error getting occupation name for code $occupationCode: $e',
      );
      return occupationCode.toString();
    }
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    MedicalProvider medicalProvider,
  ) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => context.go('/medical-company-details'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Back'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: medicalProvider.isLoading ? null : _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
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
class _DdMmYyyyInputFormatter extends TextInputFormatter {
  final FocusNode? focusNode;
  _DdMmYyyyInputFormatter([this.focusNode]);
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (oldValue.text == newValue.text) {
      return newValue;
    }
    final text = newValue.text;
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    final limitedDigits =
        digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;
    String formatted = '';
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 2) {
        formatted += '/';
      } else if (i == 4) {
        formatted += '/';
      }
      formatted += limitedDigits[i];
    }
    int cursorPosition = formatted.length;
    if (oldValue.text.length > newValue.text.length) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^\d]'), '');
      final newDigits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
      if (oldDigits.length > newDigits.length) {
        final digitCount = newDigits.length;
        if (digitCount <= 2) {
          cursorPosition = digitCount;
        } else if (digitCount <= 4) {
          cursorPosition = digitCount + 1;
        } else {
          cursorPosition = digitCount + 2;
        }
      }
    } else {
      final digitCount = limitedDigits.length;
      if (digitCount <= 2) {
        cursorPosition = digitCount;
      } else if (digitCount <= 4) {
        cursorPosition = digitCount + 1;
      } else {
        cursorPosition = digitCount + 2;
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}