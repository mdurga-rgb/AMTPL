import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/app_logger.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/medical/medical_member_response.dart';
import '../../models/medical/medical_member_request.dart'
    show MedicalMemberRequest;
import '../../models/medical/medical_member_request.dart'
    as request_models
    show HdfAnswer;
import '../../screens/widgets/medical_bottom_sheet_dropdown.dart';
import '../../core/utils/date_conversion_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/medical/medical_bind_info_response.dart';
import 'package:flutter/services.dart' show rootBundle, TextInputFormatter;
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import '../medical/download_helper_stub.dart'
    if (dart.library.html) '../medical/download_helper_web.dart'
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
class MedicalEndorsementMemberDetailsScreen extends StatefulWidget {
  const MedicalEndorsementMemberDetailsScreen({super.key});
  @override
  State<MedicalEndorsementMemberDetailsScreen> createState() =>
      _MedicalEndorsementMemberDetailsScreenState();
}
class _MedicalEndorsementMemberDetailsScreenState
    extends State<MedicalEndorsementMemberDetailsScreen> {
  String _selectedMemberType = 'EMPLOYEE';
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _sponsorIdController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController();
  final _dobFocusNode = FocusNode();
  bool _isDobFieldVisible = true;
  bool _isMarried = false;
  int? _selectedClassCode;
  int? _selectedRelationCode;
  int? _selectedEmployeeSponsorId;
  bool _hasAttemptedValidation = false;
  String? _policyNo;
  String? _endorsementNo;
  String? _endorsementType;
  String? _sponsorNo;
  @override
  void initState() {
    super.initState();
    _isDobFieldVisible = _memberIdController.text.trim().startsWith('1');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeFromRoute();
      _loadMemberDetails();
    });
  }
  @override
  void dispose() {
    _memberIdController.dispose();
    _sponsorIdController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _dobFocusNode.dispose();
    super.dispose();
  }
  void _initializeFromRoute() {
    final uri = GoRouterState.of(context).uri;
    _policyNo = uri.queryParameters['policyNo'];
    _endorsementNo = uri.queryParameters['endorsementNo'];
    _endorsementType =
        uri.queryParameters['endorsementType'] ?? 'member-edition';
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    if (_endorsementType == 'member-edition' ||
        _endorsementType == 'member-addition') {
      final bindInfoEndData = endorsementsProvider.bindInfoEndData;
      _sponsorNo = bindInfoEndData?.companyDetails?.sponsorNo;
    } else if (_endorsementType == 'member-deletion') {}
    if (_endorsementType == 'member-edition' ||
        _endorsementType == 'member-addition') {
      endorsementsProvider.clearMemberAdditionList();
    }
  }
  Future<void> _loadMemberDetails() async {
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.regNo == null) {
      return;
    }
    AppLogger.d(
      '✅ [ENDORSEMENT_MEMBER_DETAILS] Endorsement flow - starting with fresh member list',
    );
  }
  Future<void> _saveAndAddMore() async {
    setState(() {
      _hasAttemptedValidation = true;
    });
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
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
    final bindInfoEndData = endorsementsProvider.bindInfoEndData;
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
      final relationItem = bindInfoEndData?.relationDDL?.firstWhere(
        (item) => item.code == relationCode && item.memberType == 'DEPENDENT',
        orElse:
            () => RelationItem(
              code: relationCode,
              descEn: 'Relation',
              memberType: 'DEPENDENT',
            ),
      );
      relationDescription = relationItem?.descEn ?? 'Relation';
    } else if (_selectedMemberType == 'EMPLOYEE') {
      final employeeRelations =
          bindInfoEndData?.relationDDL
              ?.where((item) => item.memberType == 'EMPLOYEE')
              .toList() ??
          [];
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
    final classItem = bindInfoEndData?.classDDL?.firstWhere(
      (item) => item.classCode == _selectedClassCode,
      orElse: () {
        final defaultClass =
            bindInfoEndData.classDDL?.isNotEmpty == true
                ? bindInfoEndData.classDDL!.first
                : null;
        if (defaultClass != null) {
          return ClassItem(
            classCode: _selectedClassCode ?? defaultClass.classCode,
            productCode: defaultClass.productCode,
            planCode: defaultClass.planCode,
            loadingTypeCode: defaultClass.loadingTypeCode,
            premiumCode: defaultClass.premiumCode,
            className: 'Class ${_selectedClassCode ?? defaultClass.classCode}',
            displayName: defaultClass.displayName,
            classPriority: defaultClass.classPriority,
          );
        } else {
          return ClassItem(
            classCode: _selectedClassCode ?? 1,
            productCode: 0,
            planCode: 0,
            loadingTypeCode: 0,
            premiumCode: 0,
            className: 'Class ${_selectedClassCode ?? 1}',
            displayName: 'Class ${_selectedClassCode ?? 1}',
            classPriority: 0,
          );
        }
      },
    );
    final className =
        classItem?.className ?? 'Class ${_selectedClassCode ?? 1}';
    final birthDateH = _dobController.text.trim();
    String? birthDateGFinal;
    String? birthDateHFinal;
    if (birthDateH.isNotEmpty) {
      final parts = birthDateH.split('/');
      if (parts.length == 3) {
        birthDateHFinal = '${parts[2]}-${parts[1]}-${parts[0]}';
      } else {
        birthDateHFinal = birthDateH;
      }
      birthDateGFinal = null;
    } else {
      birthDateHFinal = null;
      birthDateGFinal = null;
    }
    int sponsorNoInt = 0;
    if (_selectedMemberType == 'DEPENDENT') {
      sponsorNoInt =
          _selectedEmployeeSponsorId ??
          (int.tryParse(_sponsorIdController.text) ?? 0);
    } else {
      sponsorNoInt = int.tryParse(_sponsorNo ?? '0') ?? 0;
    }
    final memberRequest = MedicalMemberRequest(
      memberType: _selectedMemberType ?? 'EMPLOYEE',
      idTypeCode: 1,
      identityNo: identityNo,
      sponsorNo: sponsorNoInt,
      idExpiry: '',
      birthDateG: birthDateGFinal ?? '',
      birthDateH: birthDateHFinal ?? '',
      name: 'Member $identityNo',
      className: className,
      classCode: _selectedClassCode ?? 0,
      relation: relationDescription,
      relationCode: relationCode,
      genderCode: 1,
      nationalityCode: 1,
      occupationCode: 1,
      maritalStatusCode: _isMarried ? 1 : 0,
      mobileNo: _mobileController.text.trim(),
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
      maritalStatus: _isMarried ? 'Married'.tr() : 'Single'.tr(),
      hdf:
          bindInfoEndData?.hdfDDL != null
              ? bindInfoEndData!.hdfDDL!.map((hdfItem) {
                return request_models.HdfAnswer(
                  identityNo: identityNo,
                  code: hdfItem.questionNo ?? 0,
                  value: 'NO',
                );
              }).toList()
              : [],
    );
    final member = Member(
      memberType: _selectedMemberType,
      idTypeCode: 1,
      identityNo: identityNo,
      sponsorNo: sponsorNoInt,
      idExpiry: '',
      birthDateG: birthDateGFinal,
      birthDateH: birthDateHFinal,
      name: 'Member $identityNo',
      className: className,
      classCode: _selectedClassCode,
      relation: relationDescription,
      relationCode: relationCode,
      genderCode: 1,
      nationalityCode: 1,
      occupationCode: 1,
      maritalStatusCode: _isMarried ? 1 : 0,
      mobileNo: _mobileController.text.trim(),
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
      remarks: null,
      maritalStatus: _isMarried ? 'Married'.tr() : 'Single'.tr(),
      hdf: null,
    );
    endorsementsProvider.addMemberToAdditionList(member);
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Member added successfully'.tr()),
        backgroundColor: AppColors.success,
      ),
    );
  }
  Future<void> _downloadTemplate(BuildContext context) async {
    try {
      final bytes = await rootBundle.load('assets/MemberUploadSheet.xlsx');
      final fileBytes = bytes.buffer.asUint8List();
      if (kIsWeb) {
        await download_helper.DownloadHelper.downloadBytes(
          fileBytes,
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
    EndorsementsProvider endorsementsProvider,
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
          try {
            if (file.path != null) {
              final fileObj = File(file.path!);
              bytes = await fileObj.readAsBytes();
            } else {
              throw Exception('File path not available');
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error reading file: ${e.toString()}'.tr()),
                  backgroundColor: AppColors.error,
                ),
              );
            }
            return;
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
        AppLogger.d(
          '🔍 [ENDORSEMENT_MEMBER_EXCEL] Parsing Excel file header row...',
        );
        final allHeaders = <String>[];
        for (int i = 0; i < headerRow.length; i++) {
          final cellValue = headerRow[i]?.toString().trim() ?? '';
          final cellValueLower = cellValue.toLowerCase();
          if (cellValue.isNotEmpty) {
            headerMap[cellValueLower] = i;
            allHeaders.add('[$i] "$cellValue"');
          }
        }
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
        if (identityNoCol == null || sponsorNoCol == null) {
          final missingCols = <String>[];
          if (identityNoCol == null) {
            missingCols.add('Identity No/Member ID'.tr());
          }
          if (sponsorNoCol == null) {
            missingCols.add('Sponsor No/Sponsor ID'.tr());
          }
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
        final mainSponsorNo = _sponsorNo;
        if (mainSponsorNo == null || mainSponsorNo.isEmpty) {
          AppLogger.d('❌ [ENDORSEMENT_MEMBER_EXCEL] Main sponsor ID not found');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Main sponsor ID not found. Please ensure endorsement is initialized.',
                ),
                backgroundColor: AppColors.error,
                duration: Duration(seconds: 5),
              ),
            );
          }
          return;
        }
        AppLogger.d(
          '🔍 [ENDORSEMENT_MEMBER_EXCEL] Main sponsor ID for comparison: $mainSponsorNo',
        );
        final rowDataList = <_RowData>[];
        for (int rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
          final row = sheet.rows[rowIndex];
          if (row.isEmpty) {
            continue;
          }
          try {
            final identityNoStr =
                (identityNoCol < row.length
                    ? row[identityNoCol]?.toString().trim()
                    : null) ??
                '';
            if (identityNoStr.isEmpty) {
              continue;
            }
            final identityNo = int.tryParse(identityNoStr) ?? 0;
            if (identityNo == 0) {
              continue;
            }
            final sponsorNoStr =
                (sponsorNoCol < row.length
                    ? row[sponsorNoCol]?.toString().trim()
                    : null) ??
                '';
            final sponsorNo = int.tryParse(sponsorNoStr) ?? 0;
            if (sponsorNoStr.isEmpty || sponsorNo == 0) {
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
          } catch (e) {
            AppLogger.d(
              '❌ [ENDORSEMENT_MEMBER_EXCEL] Error extracting row ${rowIndex + 1}: $e',
            );
            continue;
          }
        }
        final allIdentityNos = rowDataList.map((row) => row.identityNo).toSet();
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
        final employeeIdentityNosFromExisting =
            endorsementsProvider.memberAdditionList
                .where(
                  (member) =>
                      member.memberType == 'EMPLOYEE' &&
                      member.identityNo != null,
                )
                .map((member) => member.identityNo!)
                .toSet();
        final allEmployeeIdentityNos = {
          ...employeeIdentityNosFromUpload,
          ...employeeIdentityNosFromExisting,
        };
        final members = <Member>[];
        final validationErrors = <String>[];
        final bindInfoEndData = endorsementsProvider.bindInfoEndData;
        for (final rowData in rowDataList) {
          try {
            String memberType;
            if (rowData.sponsorNoStr == mainSponsorNo) {
              memberType = 'EMPLOYEE';
            } else if (rowData.sponsorNo > 0 &&
                allIdentityNos.contains(rowData.sponsorNo)) {
              memberType = 'DEPENDENT';
              if (!allEmployeeIdentityNos.contains(rowData.sponsorNo)) {
                final errorMsg =
                    'Row ${rowData.rowIndex}: DEPENDENT member has Sponsor ID "${rowData.sponsorNoStr}" that does not match any EMPLOYEE\'s Identity Number';
                validationErrors.add(errorMsg);
                continue;
              }
            } else {
              memberType = 'EMPLOYEE';
            }
            String relationDescription = rowData.relation;
            int relationCode = 1;
            if (bindInfoEndData?.relationDDL != null) {
              final filteredRelations =
                  bindInfoEndData!.relationDDL!
                      .where((item) => item.memberType == memberType)
                      .toList();
              if (filteredRelations.isNotEmpty) {
                if (rowData.relation.isNotEmpty) {
                  final relationLower = rowData.relation.toLowerCase().trim();
                  try {
                    final matchedItem = filteredRelations.firstWhere(
                      (item) =>
                          item.descEn.toLowerCase() == relationLower ||
                          (item.descAr != null &&
                              item.descAr!.toLowerCase() == relationLower),
                    );
                    relationCode = matchedItem.code;
                    relationDescription = matchedItem.descEn;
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
                    } catch (e2) {
                      if (memberType == 'EMPLOYEE') {
                        try {
                          final principalRelation = filteredRelations
                              .firstWhere((item) => item.code == 1);
                          relationCode = principalRelation.code;
                          relationDescription = principalRelation.descEn;
                        } catch (e3) {
                          relationCode = filteredRelations.first.code;
                          relationDescription = filteredRelations.first.descEn;
                        }
                      } else {
                        relationCode = filteredRelations.first.code;
                        relationDescription = filteredRelations.first.descEn;
                      }
                    }
                  }
                } else {
                  if (memberType == 'EMPLOYEE') {
                    try {
                      final principalRelation = filteredRelations.firstWhere(
                        (item) => item.code == 1,
                      );
                      relationCode = principalRelation.code;
                      relationDescription = principalRelation.descEn;
                    } catch (e) {
                      try {
                        final principalRelation = filteredRelations.firstWhere(
                          (item) => item.descEn.toUpperCase() == 'PRINCIPAL',
                        );
                        relationCode = principalRelation.code;
                        relationDescription = principalRelation.descEn;
                      } catch (e2) {
                        relationCode = filteredRelations.first.code;
                        relationDescription = filteredRelations.first.descEn;
                      }
                    }
                  } else {
                    relationCode = filteredRelations.first.code;
                    relationDescription = filteredRelations.first.descEn;
                  }
                }
              }
            }
            int classCode = 1;
            String className = 'Class 1';
            if (rowData.classStr.isNotEmpty &&
                bindInfoEndData?.classDDL != null) {
              final classCodeInt = int.tryParse(rowData.classStr) ?? 1;
              final classItem = bindInfoEndData!.classDDL!.firstWhere(
                (item) => item.classCode == classCodeInt,
                orElse: () {
                  final defaultClass =
                      bindInfoEndData.classDDL?.isNotEmpty == true
                          ? bindInfoEndData.classDDL!.first
                          : null;
                  if (defaultClass != null) {
                    return ClassItem(
                      classCode: classCodeInt,
                      productCode: defaultClass.productCode,
                      planCode: defaultClass.planCode,
                      loadingTypeCode: defaultClass.loadingTypeCode,
                      premiumCode: defaultClass.premiumCode,
                      className: 'Class $classCodeInt',
                      displayName: defaultClass.displayName,
                      classPriority: defaultClass.classPriority,
                    );
                  } else {
                    return ClassItem(
                      classCode: classCodeInt,
                      productCode: 0,
                      planCode: 0,
                      loadingTypeCode: 0,
                      premiumCode: 0,
                      className: 'Class $classCodeInt',
                      displayName: 'Class $classCodeInt',
                      classPriority: 0,
                    );
                  }
                },
              );
              classCode = classItem.classCode;
              className = classItem.className;
            }
            String? birthDateHFinal;
            if (rowData.dobStr.isNotEmpty) {
              final parts = rowData.dobStr.split('/');
              if (parts.length == 3) {
                birthDateHFinal = '${parts[2]}-${parts[1]}-${parts[0]}';
              } else {
                birthDateHFinal = rowData.dobStr;
              }
            }
            int sponsorNoInt;
            if (memberType == 'DEPENDENT') {
              sponsorNoInt = rowData.sponsorNo;
            } else {
              sponsorNoInt = int.tryParse(mainSponsorNo) ?? 0;
            }
            final member = Member(
              memberType: memberType,
              idTypeCode: 1,
              identityNo: rowData.identityNo,
              sponsorNo: sponsorNoInt,
              idExpiry: '',
              birthDateG: null,
              birthDateH: birthDateHFinal,
              name:
                  rowData.name.isNotEmpty
                      ? rowData.name
                      : 'Member ${rowData.identityNo}',
              className: className,
              classCode: classCode,
              relation: relationDescription,
              relationCode: relationCode,
              genderCode: 1,
              nationalityCode: 1,
              occupationCode: 1,
              maritalStatusCode: rowData.isMarried ? 1 : 0,
              mobileNo: rowData.mobileNo,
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
              remarks: null,
              maritalStatus: rowData.isMarried ? 'Married'.tr() : 'Single'.tr(),
              hdf: null,
            );
            members.add(member);
          } catch (e) {
            AppLogger.d(
              '❌ [ENDORSEMENT_MEMBER_EXCEL] Error processing row ${rowData.rowIndex}: $e',
            );
            validationErrors.add(
              'Row ${rowData.rowIndex}: Error processing - $e',
            );
          }
        }
        if (validationErrors.isNotEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Some rows had errors:\n${validationErrors.take(5).join("\n")}',
                ),
                backgroundColor: AppColors.warning,
                duration: const Duration(seconds: 10),
              ),
            );
          }
        }
        for (final member in members) {
          endorsementsProvider.addMemberToAdditionList(member);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Successfully uploaded ${members.length} member(s)'.tr(),
              ),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.d('❌ [ENDORSEMENT_MEMBER_EXCEL] Error uploading file: $e');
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
  int? _findColumn(Map<String, int> headerMap, List<String> possibleNames) {
    for (final name in possibleNames) {
      if (headerMap.containsKey(name)) {
        return headerMap[name];
      }
    }
    return null;
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, EndorsementsProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        endorsementsProvider,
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
                  fallbackRoute: '/endorsements',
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
                        fallbackRoute: '/endorsements',
                      ),
                ),
                title: Text('Member Details (Endorsement)'.tr()),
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
                              'Member Details (Endorsement)',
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
                            _buildMemberTypeSelection(endorsementsProvider),
                            const SizedBox(height: 24),
                            _buildAddMemberForm(endorsementsProvider),
                            const SizedBox(height: 24),
                            if (endorsementsProvider.memberAdditionList.isEmpty)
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
                                    'Added Members (${endorsementsProvider.memberAdditionList.length})',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ...endorsementsProvider.memberAdditionList
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                    final index = entry.key;
                                    final member = entry.value;
                                    return _buildMemberCard(
                                      member,
                                      index,
                                      endorsementsProvider,
                                    );
                                  }),
                            ],
                          ],
                        ),
                      ),
                    ),
                    _buildNavigationButtons(context, endorsementsProvider),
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
  Widget _buildMemberTypeSelection(EndorsementsProvider endorsementsProvider) {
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
      },
    );
  }
  Widget _buildAddMemberForm(EndorsementsProvider endorsementsProvider) {
    final bindInfoEndData = endorsementsProvider.bindInfoEndData;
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
                  items:
                      bindInfoEndData?.relationDDL
                          ?.where((item) => item.memberType == 'DEPENDENT')
                          .toList() ??
                      [],
                  selectedValue: _selectedRelationCode?.toString(),
                  label: 'Relation',
                  hint: 'Select relation'.tr(),
                  errorText:
                      _hasAttemptedValidation && _selectedRelationCode == null
                          ? 'Please select relation'
                          : null,
                  isLoading: false,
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
                        endorsementsProvider.memberAdditionList
                            .where(
                              (member) =>
                                  member.memberType == 'EMPLOYEE' &&
                                  member.identityNo != null,
                            )
                            .toList();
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
                      getCode: (member) => member.identityNo?.toString() ?? '',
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
                  },
                ),
              ),
              const SizedBox(height: 16),
              MedicalBottomSheetDropdown<ClassItem>(
                items: bindInfoEndData?.classDDL ?? [],
                selectedValue: _selectedClassCode?.toString(),
                label: 'Insurance Class'.tr(),
                hint: 'Select insurance class',
                errorText:
                    _hasAttemptedValidation && _selectedClassCode == null
                        ? 'Please select insurance class'
                        : null,
                isLoading: false,
                getCode: (item) => item.classCode.toString(),
                getDisplayText: (item, language) => item.className,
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
                  onPressed:
                      endorsementsProvider.isLoading ? null : _saveAndAddMore,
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
              _buildBulkUploadAccordion(context, endorsementsProvider),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildBulkUploadAccordion(
    BuildContext context,
    EndorsementsProvider endorsementsProvider,
  ) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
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
              _buildFileUploadArea(context, endorsementsProvider),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildFileUploadArea(
    BuildContext context,
    EndorsementsProvider endorsementsProvider,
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
          Icon(Icons.cloud_upload, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            'Drag and drop Excel file here'.tr(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'or'.tr(),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed:
                endorsementsProvider.isLoading
                    ? null
                    : () => _uploadExcelFile(context, endorsementsProvider),
            icon: const Icon(Icons.file_upload),
            label: Text('Choose File'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildMemberCard(
    Member member,
    int index,
    EndorsementsProvider endorsementsProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          member.name ?? 'Member ${index + 1}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${'ID:'.tr()} ${member.identityNo ?? "N/A"}'),
            Text(
              'Type: ${member.memberType ?? (member.sponsorNo == int.tryParse(_sponsorNo ?? '0') ? 'EMPLOYEE' : 'DEPENDENT')}',
            ),
            if (member.className != null)
              Text('Class: ${member.className}'.tr()),
            if (member.mobileNo != null)
              Text('Mobile: ${member.mobileNo}'.tr()),
            Text('${'Status:'.tr()} ${member.maritalStatus ?? "N/A"}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: AppColors.error),
          onPressed: () {
            _showDeleteMemberDialog(
              context,
              member,
              index,
              endorsementsProvider,
            );
          },
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMemberDetailRow('Name', member.name ?? 'N/A'),
                _buildMemberDetailRow(
                  'Identity Number',
                  member.identityNo?.toString() ?? 'N/A',
                ),
                _buildMemberDetailRow(
                  'Sponsor Number',
                  member.sponsorNo?.toString() ?? 'N/A',
                ),
                _buildMemberDetailRow(
                  'Member Type',
                  member.memberType ??
                      (member.sponsorNo == int.tryParse(_sponsorNo ?? '0')
                          ? 'EMPLOYEE'
                          : 'DEPENDENT'),
                ),
                _buildMemberDetailRow(
                  'Date of Birth (Hijri)',
                  DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
                        member.birthDateH,
                      ) ??
                      'N/A',
                ),
                if (member.className != null)
                  _buildMemberDetailRow('Class', member.className!),
                if (member.relation != null)
                  _buildMemberDetailRow('Relation', member.relation!),
                if (member.mobileNo != null)
                  _buildMemberDetailRow('Mobile', member.mobileNo!),
                _buildMemberDetailRow(
                  'Marital Status',
                  member.maritalStatus ?? 'N/A',
                ),
                _buildMemberDetailRow(
                  'Nationality',
                  _getNationalityName(
                    member.nationalityCode,
                    endorsementsProvider,
                  ),
                ),
                _buildMemberDetailRow(
                  'Occupation',
                  _getOccupationName(
                    member.occupationCode,
                    endorsementsProvider,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  String _getNationalityName(
    int? nationalityCode,
    EndorsementsProvider endorsementsProvider,
  ) {
    if (nationalityCode == null) return 'N/A'.tr();
    try {
      final bindInfoEndData = endorsementsProvider.bindInfoEndData;
      final nationalityList = bindInfoEndData?.nationalityList;
      if (nationalityList == null || nationalityList.isEmpty) {
        AppLogger.d(
          '⚠️ [ENDORSEMENT_NATIONALITY] Nationality list is empty. Data may not be loaded.',
        );
        return nationalityCode.toString();
      }
      final codeString = nationalityCode.toString();
      try {
        final nationality = nationalityList.firstWhere(
          (item) => item.natCode?.toString() == codeString,
        );
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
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
          '⚠️ [ENDORSEMENT_NATIONALITY] Nationality code $nationalityCode not found in list',
        );
        return nationalityCode.toString();
      }
    } catch (e) {
      AppLogger.d(
        '❌ [ENDORSEMENT_NATIONALITY] Error getting nationality name for code $nationalityCode: $e',
      );
      return nationalityCode.toString();
    }
  }
  String _getOccupationName(
    int? occupationCode,
    EndorsementsProvider endorsementsProvider,
  ) {
    if (occupationCode == null) return 'N/A'.tr();
    try {
      final bindInfoEndData = endorsementsProvider.bindInfoEndData;
      final occupationList = bindInfoEndData?.cchiOccupationsList;
      if (occupationList == null || occupationList.isEmpty) {
        AppLogger.d(
          '⚠️ [ENDORSEMENT_OCCUPATION] Occupation list is empty. Data may not be loaded.',
        );
        return occupationCode.toString();
      }
      final codeString = occupationCode.toString();
      try {
        final occupation = occupationList.firstWhere(
          (item) => item.occuCode == codeString,
        );
        if (occupation.occupationDesc != null &&
            occupation.occupationDesc!.isNotEmpty) {
          return occupation.occupationDesc!;
        }
        return occupationCode.toString();
      } catch (e) {
        AppLogger.d(
          '⚠️ [ENDORSEMENT_OCCUPATION] Occupation code $occupationCode not found in list',
        );
        return occupationCode.toString();
      }
    } catch (e) {
      AppLogger.d(
        '❌ [ENDORSEMENT_OCCUPATION] Error getting occupation name for code $occupationCode: $e',
      );
      return occupationCode.toString();
    }
  }
  Widget _buildMemberDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
  void _showDeleteMemberDialog(
    BuildContext context,
    Member member,
    int index,
    EndorsementsProvider endorsementsProvider,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Delete Member?'.tr()),
            content: Text(
              'Are you sure you want to delete ${member.name ?? "this member"}?'
                  .tr(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'.tr()),
              ),
              ElevatedButton(
                onPressed: () {
                  endorsementsProvider.removeMemberFromAdditionListByIndex(
                    index,
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Member deleted successfully'.tr()),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                ),
                child: Text('Delete'.tr()),
              ),
            ],
          ),
    );
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    EndorsementsProvider endorsementsProvider,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed:
                    () => NavigationHelper.safePop(
                      context,
                      fallbackRoute: '/endorsements',
                    ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(color: AppColors.primary),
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
                onPressed:
                    endorsementsProvider.memberAdditionList.isEmpty
                        ? null
                        : () {
                          if (_endorsementNo != null && _policyNo != null) {
                            context.push(
                              '/medical-health-declaration?policyNo=$_policyNo&endorsementNo=$_endorsementNo&isEndorsement=true',
                            );
                          }
                        },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: AppColors.disabled,
                ),
                child: Text('Continue'.tr()),
              ),
            ),
          ],
        ),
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
    final text = newValue.text.replaceAll(RegExp(r'[^\d/]'), '');
    final limitedText = text.length <= 10 ? text : text.substring(0, 10);
    String formatted = '';
    final digitsOnly = limitedText.replaceAll(RegExp(r'[^\d]'), '');
    for (int i = 0; i < digitsOnly.length; i++) {
      if (i == 2) {
        formatted += '/';
      } else if (i == 4) {
        formatted += '/';
      }
      formatted += digitsOnly[i];
    }
    int cursorPosition = formatted.length;
    final digitCount = digitsOnly.length;
    if (digitCount <= 2) {
      cursorPosition = digitCount;
    } else if (digitCount <= 4) {
      cursorPosition = digitCount + 1;
    } else {
      cursorPosition = digitCount + 2;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}