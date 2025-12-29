import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' if (dart.library.html) '../claims/file_stub.dart';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart'
    if (dart.library.html) '../claims/path_provider_stub.dart';
import 'package:open_file/open_file.dart'
    if (dart.library.html) '../claims/open_file_stub.dart'
    show OpenFile, ResultType;
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/utils/app_logger.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../widgets/expandable_section.dart';
import '../widgets/expandable_section.dart' as expandable;
import '../widgets/medical_bottom_sheet_dropdown.dart';
import '../../models/policy_model.dart';
import '../../models/medical/medical_endorsement_models.dart';
import '../../core/services/medical_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:dio/dio.dart';
import '../medical/download_helper_stub.dart'
    if (dart.library.html) '../medical/download_helper_web.dart'
    as download_helper;
class MemberDeletionItem {
  final String memberNumber;
  final String name;
  final String identityNumber;
  final String relation;
  final String className;
  final String dob;
  final String gender;
  final String maritalStatus;
  final String nationality;
  final String occupation;
  final String deletionDate;
  final String deletionReason;
  final String deletionReasonCode;
  final double gross;
  final double vat;
  final double total;
  MemberDeletionItem({
    required this.memberNumber,
    required this.name,
    required this.identityNumber,
    required this.relation,
    required this.className,
    required this.dob,
    required this.gender,
    required this.maritalStatus,
    required this.nationality,
    required this.occupation,
    required this.deletionDate,
    required this.deletionReason,
    required this.deletionReasonCode,
    required this.gross,
    required this.vat,
    required this.total,
  });
}
class MemberDeletionScreen extends StatefulWidget {
  final String? policyNo;
  final String? endorsementNo;
  final bool isNewFlow;
  const MemberDeletionScreen({
    super.key,
    this.policyNo,
    this.endorsementNo,
    this.isNewFlow = false,
  });
  @override
  State<MemberDeletionScreen> createState() => _MemberDeletionScreenState();
}
class _MemberDeletionScreenState extends State<MemberDeletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityNumberController = TextEditingController();
  final _deletionDateController = TextEditingController();
  Policy? _policy;
  bool _isLoading = false;
  String? _errorMessage;
  String? _endorsementNo;
  String? _regNo;
  DateTime? _selectedDeletionDate;
  String? _selectedDeletionReason;
  List<Map<String, String>> _deletionReasons = [];
  bool _showSubmitButton = false;
  bool _hasPendingEndorsement = false;
  String? _deletionTemplateUrl;
  bool get _isEditModeFromRoute =>
      widget.endorsementNo != null && widget.endorsementNo!.isNotEmpty;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPolicyDetails();
    });
  }
  @override
  void dispose() {
    _identityNumberController.dispose();
    _deletionDateController.dispose();
    super.dispose();
  }
  bool _isPending(String? status) {
    if (status == null || status.isEmpty) {
      return false;
    }
    final statusLower = status.toLowerCase().trim();
    return statusLower.contains('pending') || statusLower.contains('pend');
  }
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
  Future<void> _loadPolicyDetails() async {
    if (widget.policyNo == null || widget.policyNo!.isEmpty) {
      setState(() {
        _errorMessage = 'Policy number is required'.tr();
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final policiesProvider = Provider.of<PoliciesProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final endorsementsProvider = Provider.of<EndorsementsProvider>(
        context,
        listen: false,
      );
      final policy = policiesProvider.policies.firstWhere(
        (p) => p.policyNo == widget.policyNo,
        orElse: () => Policy(policyNo: widget.policyNo),
      );
      if (endorsementsProvider.policies.isEmpty &&
          policiesProvider.policies.isNotEmpty) {
        endorsementsProvider.setPolicies(policiesProvider.policies);
      }
      _regNo = authProvider.regNo ?? '';
      final insuredIdNo = authProvider.identityNo ?? '';
      if (_regNo == null || _regNo!.isEmpty) {
        setState(() {
          _errorMessage = 'Registration number is required'.tr();
          _isLoading = false;
        });
        return;
      }
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      if (_isEditModeFromRoute &&
          widget.endorsementNo != null &&
          !widget.isNewFlow) {
        final existingEndorsementNo = widget.endorsementNo!;
        final bindInfoResponse = await MedicalService.getBindInfoDeletionEnd(
          regNo: _regNo!,
          policyNo: widget.policyNo!,
          endorsementNo: existingEndorsementNo,
        );
        if (!bindInfoResponse.success || bindInfoResponse.data == null) {
          setState(() {
            _errorMessage =
                bindInfoResponse.message ??
                'Failed to load deletion bind info'.tr();
            _isLoading = false;
          });
          return;
        }
        if (bindInfoResponse.data!.status?.statusCode == 'F') {
          setState(() {
            _errorMessage =
                bindInfoResponse.data!.status?.statusDesc ??
                'Endorsement cannot be edited'.tr();
            _isLoading = false;
          });
          return;
        }
        final bindInfoData = bindInfoResponse.data!;
        endorsementsProvider.setBindInfoDeletionData(bindInfoData);
        if (bindInfoData.deletionReasonList != null) {
          _deletionReasons =
              bindInfoData.deletionReasonList!.map((reason) {
                return {
                  'code': reason.code.toString(),
                  'name': reason.descEn,
                  'nameAr': reason.descAr ?? reason.descEn,
                };
              }).toList();
        } else {
          _deletionReasons = [];
        }
        if (bindInfoData.employeeList != null &&
            bindInfoData.employeeList!.isNotEmpty) {
          final preloadedMembers =
              bindInfoData.employeeList!.map((employee) {
                return MemberCorrectionItem(
                  sno: employee.sno,
                  memberType: employee.memberType,
                  name: employee.name,
                  className: employee.className,
                  dob: employee.dob,
                  relation: employee.relation,
                  relationCode: employee.relationCode,
                  gender: employee.gender,
                  genderCode: employee.genderCode,
                  identityNo: employee.identityNo,
                  identityExpiryDate: employee.identityExpiryDate,
                  sponsorId: employee.sponsorId,
                  mobileNumber: employee.mobileNumber,
                  maritalStatus: employee.maritalStatus,
                  maritalStatusCode: employee.maritalStatusCode,
                  buildingNo: employee.buildingNo,
                  streetName: employee.streetName,
                  districtName: employee.districtName,
                  city: employee.city,
                  cityCode: employee.cityCode,
                  postCode: employee.postCode,
                  additionalNo: employee.additionalNo,
                  nationalityCode: employee.nationalityCode,
                  occupationCode: employee.occupationCode,
                  weight: employee.weight,
                  height: employee.height,
                  isVerified: employee.isVerified,
                  memberNo: employee.memberNo,
                  enrollmentDate: employee.enrollmentDate,
                  gross: employee.gross,
                  vatAmount: employee.vatAmount,
                  totalAmount: employee.totalAmount,
                  deletionDate: employee.deletionDate,
                  deletionReasonCode: employee.deletionReasonCode,
                  deletionReason: employee.deletionReason,
                );
              }).toList();
          endorsementsProvider.setDeletionMembersList(preloadedMembers);
        }
        setState(() {
          _policy = policy;
          _endorsementNo = bindInfoData.endorsementNo ?? existingEndorsementNo;
          _isLoading = false;
          _deletionTemplateUrl = endorsementsProvider.endoDeleteBulkUrl;
        });
      } else {
        final success = await endorsementsProvider
            .initializeMemberDeletionEndorsement(
              _regNo!,
              widget.policyNo!,
              insuredIdNo,
              policiesProvider: policiesProvider,
              authProvider: authProvider,
              languageProvider: languageProvider,
              clearExistingData: true,
            );
        if (!success) {
          setState(() {
            _errorMessage =
                endorsementsProvider.error ??
                'Failed to initialize member deletion';
            _isLoading = false;
          });
          return;
        }
        final bindInfoData = endorsementsProvider.bindInfoDeletionData;
        if (bindInfoData != null && bindInfoData.deletionReasonList != null) {
          _deletionReasons =
              bindInfoData.deletionReasonList!.map((reason) {
                return {
                  'code': reason.code.toString(),
                  'name': reason.descEn,
                  'nameAr': reason.descAr ?? reason.descEn,
                };
              }).toList();
        } else {
          _deletionReasons = [];
        }
        final endorsementNo = endorsementsProvider.memberDeletionEndorsementNo;
        const hasPending = false;
        setState(() {
          _policy = policy;
          _endorsementNo = endorsementNo ?? 'PENDING'.tr();
          _hasPendingEndorsement = hasPending;
          _isLoading = false;
          _deletionTemplateUrl = endorsementsProvider.endoDeleteBulkUrl;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load policy details: $e';
        _isLoading = false;
      });
    }
  }
  Future<void> _handleAddMember() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedDeletionReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select deletion reason'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedDeletionDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select deletion date'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_regNo == null ||
        _regNo!.isEmpty ||
        _endorsementNo == null ||
        _endorsementNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for data to load'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final deletionDate = DateFormat(
      'yyyy-MM-dd',
    ).format(_selectedDeletionDate!);
    final selectedReasonItem = _deletionReasons.firstWhere(
      (reason) => reason['code'] == _selectedDeletionReason,
      orElse: () => <String, String>{},
    );
    if (selectedReasonItem.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid deletion reason selected'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final deletionReasonCode = int.tryParse(selectedReasonItem['code'] ?? '');
    final deletionReason =
        isArabic
            ? (selectedReasonItem['nameAr'] ?? selectedReasonItem['name'] ?? '')
            : (selectedReasonItem['name'] ?? '');
    if (deletionReasonCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid deletion reason code'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final existingMemberIds =
          endorsementsProvider.deletionMembersList
              .map((m) => m.memberNo ?? m.identityNo?.toString() ?? '')
              .where((id) => id.isNotEmpty)
              .toSet();
      final success = await endorsementsProvider.getMembersForDeletion(
        _regNo!,
        widget.policyNo!,
        _endorsementNo!,
        [_identityNumberController.text],
        deletionDate,
        memberType: 'EMPLOYEE',
        isPolicyCancellation: false,
      );
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              endorsementsProvider.error ?? ('Failed to add member'.tr()),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      } else {
        final members = endorsementsProvider.deletionMembersList;
        for (int i = 0; i < members.length; i++) {
          final member = members[i];
          final memberId =
              member.memberNo ?? member.identityNo?.toString() ?? '';
          if (memberId.isNotEmpty && !existingMemberIds.contains(memberId)) {
            endorsementsProvider.updateMemberDeletionDetails(
              i,
              deletionDate,
              deletionReasonCode,
              deletionReason,
            );
          }
        }
        setState(() {
          _identityNumberController.clear();
          _selectedDeletionDate = null;
          _deletionDateController.clear();
          _selectedDeletionReason = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member added successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding member: $e'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  Future<void> _handleGetAllMembers() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    if (_selectedDeletionDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select deletion date'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedDeletionReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select deletion reason'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_regNo == null ||
        _regNo!.isEmpty ||
        _endorsementNo == null ||
        _endorsementNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for data to load'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final deletionDate = DateFormat(
      'yyyy-MM-dd',
    ).format(_selectedDeletionDate!);
    final selectedReasonItem = _deletionReasons.firstWhere(
      (reason) => reason['code'] == _selectedDeletionReason,
      orElse: () => <String, String>{},
    );
    if (selectedReasonItem.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid deletion reason selected'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final deletionReasonCode = int.tryParse(selectedReasonItem['code'] ?? '');
    final deletionReason =
        isArabic
            ? (selectedReasonItem['nameAr'] ?? selectedReasonItem['name'] ?? '')
            : (selectedReasonItem['name'] ?? '');
    if (deletionReasonCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid deletion reason code'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final isPolicyCancellation = true;
    setState(() {
      _isLoading = true;
    });
    try {
      final success = await endorsementsProvider.getAllMembersForDeletion(
        _regNo!,
        widget.policyNo!,
        _endorsementNo!,
        deletionDate,
        deletionReason,
        isPolicyCancellation: isPolicyCancellation,
      );
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              endorsementsProvider.error ?? ('Failed to get all members'.tr()),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      } else {
        final members = endorsementsProvider.deletionMembersList;
        for (int i = 0; i < members.length; i++) {
          endorsementsProvider.updateMemberDeletionDetails(
            i,
            deletionDate,
            deletionReasonCode,
            deletionReason,
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('All members retrieved successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error getting members: $e'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  Future<void> _removeMember(int index) async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    final members = endorsementsProvider.deletionMembersList;
    if (index < 0 || index >= members.length) {
      return;
    }
    final member = members[index];
    final bool isLocalOnlyMember =
        member.memberNo == null || member.memberNo!.isEmpty;
    if (isLocalOnlyMember) {
      endorsementsProvider.removeMemberFromDeletionListByIndex(index);
      setState(() {
        _showSubmitButton = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Member removed successfully'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
      return;
    }
    if (_regNo == null ||
        _regNo!.isEmpty ||
        _endorsementNo == null ||
        _endorsementNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for data to load'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final success = await endorsementsProvider.removeMemberFromDeletion(
        _regNo!,
        widget.policyNo!,
        _endorsementNo!,
        member,
        deleteType: 'string',
      );
      if (!success) {
        final shouldRemoveLocally = await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text('API Removal Failed'.tr()),
                content: Text(
                  'Failed to remove member from server: ${endorsementsProvider.error ?? 'Unknown error'}. '
                          'Do you want to remove it from the local list anyway?'
                      .tr(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('Cancel'.tr()),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(
                      'Remove Locally'.tr(),
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
        );
        if (shouldRemoveLocally == true) {
          endorsementsProvider.removeMemberFromDeletionListByIndex(index);
          setState(() {
            _showSubmitButton = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Member removed from local list'.tr()),
              backgroundColor: AppColors.warning,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                endorsementsProvider.error ?? ('Failed to remove member'.tr()),
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } else {
        setState(() {
          _showSubmitButton = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member removed successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      final shouldRemoveLocally = await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('Error Removing Member'.tr()),
              content: Text(
                'An error occurred: $e. Do you want to remove it from the local list anyway?'
                    .tr(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('Cancel'.tr()),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(
                    'Remove Locally'.tr(),
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
      );
      if (shouldRemoveLocally == true) {
        endorsementsProvider.removeMemberFromDeletionListByIndex(index);
        setState(() {
          _showSubmitButton = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member removed from local list'.tr()),
            backgroundColor: AppColors.warning,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error removing member: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  Future<void> _removeAllMembers() async {
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    if (endorsementsProvider.deletionMembersList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No members to remove'.tr()),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    if (_regNo == null ||
        _regNo!.isEmpty ||
        _endorsementNo == null ||
        _endorsementNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for data to load'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final success = await endorsementsProvider.removeAllMembersFromDeletion(
        _regNo!,
        widget.policyNo!,
        _endorsementNo!,
        deleteType: 'ALL',
      );
      if (!mounted) return;
      if (success) {
        setState(() {
          _showSubmitButton = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('All members removed successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              endorsementsProvider.error ?? 'Failed to remove members'.tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error removing members: $e'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  Future<void> _downloadTemplate(BuildContext context) async {
    try {
      String? templateUrl = _deletionTemplateUrl;
      if (templateUrl == null || templateUrl.isEmpty) {
        final endorsementsProvider = Provider.of<EndorsementsProvider>(
          context,
          listen: false,
        );
        templateUrl = endorsementsProvider.endoDeleteBulkUrl;
      }
      if (templateUrl == null || templateUrl.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Template URL not available'.tr()),
              backgroundColor: AppColors.warning,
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
                Text('Downloading template...'.tr()),
              ],
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      if (kIsWeb) {
        try {
          await download_helper.DownloadHelper.downloadFromUrl(
            templateUrl!,
            'DeletionEndorsement.xlsx',
          );
          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          }
        } catch (e) {
          AppLogger.d('Error downloading template from URL: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Failed to download template. Please try again later.'.tr(),
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      } else {
        try {
          final dio = Dio();
          final response = await dio.get(
            templateUrl!,
            options: Options(responseType: ResponseType.bytes),
          );
          final templateData = Uint8List.fromList(response.data);
          final directory = await getTemporaryDirectory();
          final file = File('${directory.path}/DeletionEndorsement.xlsx');
          await file.writeAsBytes(templateData);
          final result = await OpenFile.open(file.path);
          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            if (result.type != ResultType.done) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to open file: ${result.message}'.tr()),
                  backgroundColor: AppColors.error,
                  duration: const Duration(seconds: 5),
                ),
              );
            }
          }
        } catch (e) {
          AppLogger.d('Error downloading or saving file on mobile: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Failed to download template. Please try again later.'.tr(),
                ),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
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
            content: Text('Error downloading template: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
  Future<void> _uploadExcelFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );
      if (result == null || result.files.isEmpty) {
        return;
      }
      final file = result.files.single;
      Uint8List? bytes;
      if (kIsWeb) {
        bytes = file.bytes;
      } else {
        if (file.path != null) {
          final fileObj = File(file.path!);
          bytes = Uint8List.fromList(await fileObj.readAsBytes());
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
      for (int i = 0; i < headerRow.length; i++) {
        final cellValue = _normalizeHeaderName(headerRow[i]?.toString() ?? '');
        if (cellValue.isNotEmpty) {
          headerMap[cellValue] = i;
        }
      }
      final identityNoCol = _findColumn(headerMap, [
        'identity number'.tr(),
        'identity no'.tr(),
        'identityno'.tr(),
        'identity_number'.tr(),
        'identity-number'.tr(),
        'member id'.tr(),
        'memberid'.tr(),
        'id',
        'identity number',
        'identity no',
        'identityno',
        'member id',
        'memberid',
      ]);
      final memberTypeCol = _findColumn(headerMap, [
        'member type'.tr(),
        'membertype',
        'member_type',
        'member-type',
        'member category'.tr(),
        'membercategory',
        'type',
      ]);
      final deletionDateCol = _findColumn(headerMap, [
        'deletion date'.tr(),
        'deletiondate',
        'deletion_date',
        'deletion-date',
        'effective date'.tr(),
        'effectivedate',
        'date',
      ]);
      final deletionReasonCol = _findColumn(headerMap, [
        'deletion reason'.tr(),
        'deletionreason',
        'deletion_reason',
        'deletion-reason',
        'reason'.tr(),
        'reason',
      ]);
      if (identityNoCol == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Identity Number column not found in Excel'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final parsedMembers = <Map<String, String>>[];
      DateTime? excelDeletionDate;
      String? excelReasonText;
      for (int rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
        final row = sheet.rows[rowIndex];
        if (row.isEmpty) continue;
        final identityNo = _normalizeIdentityValue(
          row[identityNoCol]?.toString() ?? '',
        );
        if (identityNo.isEmpty) continue;
        if (excelDeletionDate == null && deletionDateCol != null) {
          excelDeletionDate = _parseExcelDate(row[deletionDateCol]);
        }
        if (excelReasonText == null &&
            deletionReasonCol != null &&
            row[deletionReasonCol] != null) {
          final reasonCandidate = row[deletionReasonCol].toString().trim();
          if (reasonCandidate.isNotEmpty) {
            excelReasonText = reasonCandidate;
          }
        }
        String memberTypeValue = 'EMPLOYEE';
        if (memberTypeCol != null && row[memberTypeCol] != null) {
          final rawType = row[memberTypeCol].toString().trim().toUpperCase();
          if (rawType == 'EMPLOYEE' || rawType == 'DEPENDENT') {
            memberTypeValue = rawType;
          }
        }
        parsedMembers.add({
          'identity': identityNo,
          'memberType': memberTypeValue,
        });
      }
      if (parsedMembers.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No valid member IDs found in Excel file'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      if (excelDeletionDate == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Deletion Date column is missing or invalid'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      _selectedDeletionDate = excelDeletionDate;
      _deletionDateController.text = DateFormat(
        'dd/MM/yyyy',
      ).format(excelDeletionDate);
      final deletionDate = DateFormat(
        'yyyy-MM-dd',
      ).format(excelDeletionDate.toLocal());
      final memberIdList =
          parsedMembers
              .map((m) => m['identity'] ?? '')
              .where((id) => id.isNotEmpty)
              .toList();
      final memberItems =
          parsedMembers
              .map(
                (m) => MemberIdListItem(
                  memberType: m['memberType'] ?? 'EMPLOYEE',
                  identityNo: m['identity'] ?? '',
                  deletionDate: deletionDate,
                ),
              )
              .where((m) => m.identityNo.isNotEmpty)
              .toList();
      final isArabic =
          Provider.of<LanguageProvider>(
            context,
            listen: false,
          ).locale.languageCode ==
          'ar';
      int? deletionReasonCode;
      String? deletionReason;
      if (excelReasonText != null && excelReasonText.trim().isNotEmpty) {
        final reasonMatch = _matchDeletionReason(
          excelReasonText,
          isArabic: isArabic,
        );
        deletionReasonCode = reasonMatch?['code'] as int?;
        deletionReason = reasonMatch?['label'] as String?;
      } else if (_selectedDeletionReason != null) {
        final selectedReasonItem = _deletionReasons.firstWhere(
          (reason) => reason['code'] == _selectedDeletionReason,
          orElse: () => <String, String>{},
        );
        if (selectedReasonItem.isNotEmpty) {
          deletionReasonCode = int.tryParse(selectedReasonItem['code'] ?? '');
          deletionReason =
              isArabic
                  ? (selectedReasonItem['nameAr'] ??
                      selectedReasonItem['name'] ??
                      '')
                  : (selectedReasonItem['name'] ?? '');
        }
      }
      if (_regNo == null ||
          _regNo!.isEmpty ||
          _endorsementNo == null ||
          _endorsementNo!.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please wait for data to load'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final endorsementsProvider = Provider.of<EndorsementsProvider>(
        context,
        listen: false,
      );
      final existingMemberIds =
          endorsementsProvider.deletionMembersList
              .map((m) => m.memberNo ?? m.identityNo?.toString() ?? '')
              .where((id) => id.isNotEmpty)
              .toSet();
      setState(() {
        _isLoading = true;
      });
      try {
        final success = await endorsementsProvider.getMembersForDeletion(
          _regNo!,
          widget.policyNo!,
          _endorsementNo!,
          memberIdList,
          deletionDate,
          memberType: 'EMPLOYEE',
          isPolicyCancellation: false,
          memberItems: memberItems,
        );
        if (!success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  endorsementsProvider.error ??
                      'Failed to get members from Excel',
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
        } else {
          if (deletionReasonCode != null && deletionReason != null) {
            final members = endorsementsProvider.deletionMembersList;
            for (int i = 0; i < members.length; i++) {
              final member = members[i];
              final memberId =
                  member.memberNo ?? member.identityNo?.toString() ?? '';
              if (memberId.isNotEmpty &&
                  !existingMemberIds.contains(memberId)) {
                endorsementsProvider.updateMemberDeletionDetails(
                  i,
                  deletionDate,
                  deletionReasonCode,
                  deletionReason,
                );
              }
            }
          }
          if (mounted) {
            final memberCount = endorsementsProvider.deletionMembersList.length;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '$memberCount ${'member(s) added successfully'.tr()}',
                ),
                backgroundColor: AppColors.success,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error uploading Excel: $e'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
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
  int? _findColumn(Map<String, int> headerMap, List<String> possibleNames) {
    for (final name in possibleNames) {
      final normalized = _normalizeHeaderName(name);
      if (normalized.isEmpty) continue;
      if (headerMap.containsKey(normalized)) {
        return headerMap[normalized];
      }
    }
    return null;
  }
  String _normalizeHeaderName(String value) {
    final trimmed = value.trim().toLowerCase();
    if (trimmed.isEmpty) return '';
    return trimmed.replaceAll(RegExp(r'[\s_\-]+'), '');
  }
  String _normalizeIdentityValue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.replaceAll(RegExp(r'\s+'), '');
  }
  DateTime? _parseExcelDate(dynamic rawValue) {
    if (rawValue == null) return null;
    if (rawValue is DateTime) return rawValue;
    if (rawValue is num) {
      final excelEpoch = DateTime(1899, 12, 30);
      final milliseconds = (rawValue * Duration.millisecondsPerDay).round();
      return excelEpoch.add(Duration(milliseconds: milliseconds));
    }
    final value = rawValue.toString().trim();
    if (value.isEmpty) return null;
    final formats = [
      DateFormat('dd/MM/yyyy'),
      DateFormat('d/M/yyyy'),
      DateFormat('yyyy-MM-dd'),
      DateFormat('MM/dd/yyyy'),
      DateFormat('M/d/yyyy'),
    ];
    for (final fmt in formats) {
      try {
        return fmt.parseStrict(value);
      } catch (_) {}
    }
    return DateTime.tryParse(value);
  }
  Map<String, Object?>? _matchDeletionReason(
    String reasonText, {
    required bool isArabic,
  }) {
    final normalized = reasonText.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final reason in _deletionReasons) {
      final codeStr = reason['code'] ?? '';
      final nameEn = (reason['name'] ?? '').trim();
      final nameAr = (reason['nameAr'] ?? '').trim();
      final matchesEn = nameEn.toLowerCase() == normalized;
      final matchesAr = nameAr.toLowerCase() == normalized;
      if (matchesEn || matchesAr) {
        return {
          'code': int.tryParse(codeStr),
          'label':
              isArabic
                  ? (nameAr.isNotEmpty ? nameAr : nameEn)
                  : (nameEn.isNotEmpty ? nameEn : nameAr),
        };
      }
    }
    return null;
  }
  Future<void> _handleVerify() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    if (endorsementsProvider.deletionMembersList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please add members to delete'.tr()),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    if (_regNo == null ||
        _regNo!.isEmpty ||
        _endorsementNo == null ||
        _endorsementNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for data to load'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final success = await endorsementsProvider.verifyMemberDeletion(
        _regNo!,
        widget.policyNo!,
        _endorsementNo!,
      );
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              endorsementsProvider.error ?? ('Failed to verify members'.tr()),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      } else {
        setState(() {
          _showSubmitButton = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Members verified successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error verifying members: $e'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  Future<void> _handleSubmit() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    if (_regNo == null ||
        _regNo!.isEmpty ||
        _endorsementNo == null ||
        _endorsementNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for data to load'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final hasUnverifiedMembers = endorsementsProvider.deletionMembersList.any(
      (m) => m.isVerified != true,
    );
    if (hasUnverifiedMembers) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please verify members'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final success = await endorsementsProvider.submitMemberDeletion(
        _regNo!,
        widget.policyNo!,
        _endorsementNo!,
      );
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              endorsementsProvider.error ??
                  ('Failed to submit member deletion'.tr()),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      } else {
        endorsementsProvider.clearMemberDeletionData();
        try {
          final policiesProvider = Provider.of<PoliciesProvider>(
            context,
            listen: false,
          );
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          final languageProvider = Provider.of<LanguageProvider>(
            context,
            listen: false,
          );
          final identityNo = authProvider.currentUser?.identityNo;
          if (identityNo != null && identityNo.isNotEmpty) {
            await policiesProvider.fetchPolicies(
              identityNo,
              regNo: authProvider.regNo,
              language: languageProvider.locale.languageCode,
            );
            if (policiesProvider.policies.isNotEmpty) {
              endorsementsProvider.setPolicies(policiesProvider.policies);
            }
          }
        } catch (e) {
          AppLogger.d(
            '❌ [MEMBER_DELETION] Error refreshing policies after submission: $e',
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              endorsementsProvider.lastSuccessMessage ??
                  ('Member deletion submitted successfully'.tr()),
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            context.pop();
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting deletion: $e'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, ThemeProvider>(
      builder: (context, languageProvider, themeProvider, child) {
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
                title: Text('Member Deletion'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child:
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _errorMessage != null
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
                                _errorMessage!,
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
                        : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Form(
                            key: _formKey,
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
                                _buildSingleMemberCard(isArabic, themeProvider),
                                const SizedBox(height: 16),
                                _buildBulkUploadCard(isArabic, themeProvider),
                                const SizedBox(height: 24),
                                Consumer<EndorsementsProvider>(
                                  builder: (
                                    context,
                                    endorsementsProvider,
                                    child,
                                  ) {
                                    if (endorsementsProvider
                                            .deletionMembersList
                                            .isNotEmpty ||
                                        _hasPendingEndorsement) {
                                      return Column(
                                        children: [
                                          if (endorsementsProvider
                                              .deletionMembersList
                                              .isNotEmpty)
                                            _buildMemberDeletionDetailsSection(
                                              isArabic,
                                              endorsementsProvider,
                                            ),
                                          if (endorsementsProvider
                                              .deletionMembersList
                                              .isNotEmpty)
                                            const SizedBox(height: 24),
                                          _buildActionButtons(
                                            isArabic,
                                            themeProvider,
                                          ),
                                        ],
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ],
                            ),
                          ),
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
    final provider =
        endorsementsProvider ??
        Provider.of<EndorsementsProvider>(context, listen: false);
    final bindInfoData = provider.bindInfoDeletionData;
    return ExpandableSection(
      title: 'Policy Details'.tr(),
      icon: Icons.description,
      initiallyExpanded: true,
      child: Column(
        children: [
          _buildInfoRow(
            'Policy Number'.tr(),
            bindInfoData?.policyNo?.toString() ??
                _policy?.policyNo ??
                widget.policyNo ??
                'N/A',
          ),
          const SizedBox(height: 12),
          _buildEndorsementNoRow(
            bindInfoData?.endorsementNo ?? _endorsementNo ?? 'N/A',
            _hasPendingEndorsement,
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Inception Date'.tr(), _policy?.fromDate ?? 'N/A'),
          const SizedBox(height: 12),
          _buildInfoRow('Expiry Date'.tr(), _policy?.toDate ?? 'N/A'),
        ],
      ),
    );
  }
  Future<void> _handleCancel() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    if (_endorsementNo == null || _endorsementNo!.isEmpty) {
      context.pop();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Cancel'.tr()),
            content: Text(
              'Are you sure you want to cancel this endorsement?'.tr(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('No'.tr()),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  'Yes'.tr(),
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await MedicalService.cancelEndorsement(
        endorsementNo: _endorsementNo!,
      );
      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Endorsement cancelled successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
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
          endorsementsProvider.setPolicies(policiesProvider.policies);
        }
        endorsementsProvider.clearMemberDeletionData();
        if (mounted) {
          context.pop();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.message ?? ('Failed to cancel endorsement'.tr()),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error cancelling endorsement: $e'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  Widget _buildDeletionDatePicker(bool isArabic) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    return TextFormField(
      key: ValueKey(_selectedDeletionDate?.toString() ?? 'no-date'),
      readOnly: true,
      controller: _deletionDateController,
      decoration: InputDecoration(
        labelText: 'Deletion Date'.tr(),
        hintText: 'Select deletion date'.tr(),
        prefixIcon: const Icon(Icons.calendar_today),
        suffixIcon: const Icon(Icons.arrow_drop_down),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderFocused, width: 2),
        ),
      ),
      onTap: () async {
        final now = DateTime.now();
        final lastDate = now;
        final firstDate = now;
        DateTime initialDate = _selectedDeletionDate ?? lastDate;
        if (initialDate.isBefore(firstDate)) {
          initialDate = firstDate;
        } else if (initialDate.isAfter(lastDate)) {
          initialDate = lastDate;
        }
        final locale = languageProvider.locale;
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: firstDate,
          lastDate: lastDate,
          locale: locale,
          builder: (context, child) {
            return Directionality(
              textDirection: languageProvider.textDirection,
              child: Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(
                    context,
                  ).colorScheme.copyWith(primary: AppColors.primary),
                ),
                child: child!,
              ),
            );
          },
        );
        if (picked != null) {
          setState(() {
            _selectedDeletionDate = picked;
            _deletionDateController.text = DateFormat(
              'yyyy-MM-dd',
            ).format(picked);
          });
        }
      },
      validator: (value) {
        if (_selectedDeletionDate == null) {
          return 'Please select deletion date'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildSingleMemberCard(bool isArabic, ThemeProvider themeProvider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_add, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  'Single Member'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _identityNumberController,
              decoration: InputDecoration(
                labelText: 'Identity Number'.tr(),
                hintText: 'Enter identity number'.tr(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter identity number'.tr();
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildDeletionDatePicker(isArabic),
            const SizedBox(height: 16),
            MedicalBottomSheetDropdown<Map<String, String>>(
              items: _deletionReasons,
              selectedValue: _selectedDeletionReason,
              label: 'Deletion Reason'.tr(),
              hint: 'Select Deletion Reason'.tr(),
              getCode: (item) => item['code'] ?? '',
              getDisplayText:
                  (item, language) =>
                      language == 'ar'
                          ? (item['nameAr'] ?? '')
                          : (item['name'] ?? ''),
              onChanged: (value) {
                setState(() {
                  _selectedDeletionReason = value;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleAddMember,
                    icon: const Icon(Icons.add),
                    label: Text('Add Member'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeProvider.primaryColor,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleGetAllMembers,
                    icon: const Icon(Icons.people),
                    label: Text('Get All Members'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeProvider.primaryColor,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildBulkUploadCard(bool isArabic, ThemeProvider themeProvider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.upload_file, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  'Bulk Upload'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Upload an Excel file containing member details to be deleted'
                  .tr(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadTemplate(context),
                    icon: const Icon(Icons.download),
                    label: Text('Download Template'.tr()),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _uploadExcelFile,
                    icon: const Icon(Icons.upload),
                    label: Text('Upload Excel'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeProvider.primaryColor,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildMemberDeletionDetailsSection(
    bool isArabic,
    EndorsementsProvider endorsementsProvider,
  ) {
    final memberCount = endorsementsProvider.deletionMembersList.length;
    final isBusy = _isLoading || endorsementsProvider.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Member Deletion Details'.tr(),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$memberCount ${'members'.tr()}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: isBusy ? null : _removeAllMembers,
                  icon:
                      isBusy
                          ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.error,
                              ),
                            ),
                          )
                          : const Icon(
                            Icons.delete_forever,
                            color: AppColors.error,
                          ),
                  label: Text(
                    'Delete All'.tr(),
                    style: const TextStyle(color: AppColors.error),
                  ),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...endorsementsProvider.deletionMembersList.asMap().entries.map((
          entry,
        ) {
          final index = entry.key;
          final member = entry.value;
          return _buildMemberDeletionCard(member, index, isArabic);
        }),
      ],
    );
  }
  Widget _buildMemberDeletionCard(
    MemberCorrectionItem member,
    int index,
    bool isArabic,
  ) {
    return expandable.ExpandableCard(
      headerWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${'Member'.tr()} ${index + 1}: ${member.name ?? 'N/A'}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${'Identity Number'.tr()}: ${member.identityNo?.toString() ?? 'N/A'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${'Class'.tr()}: ${member.className ?? 'N/A'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                member.isVerified == true ? Icons.check_circle : Icons.error,
                color:
                    member.isVerified == true
                        ? AppColors.success
                        : AppColors.error,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                member.isVerified == true
                    ? 'Verified'.tr()
                    : 'Not Verified'.tr(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      member.isVerified == true
                          ? AppColors.success
                          : AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
      icon: Icons.person,
      initiallyExpanded: false,
      child: Column(
        children: [
          _buildInfoRow('Member Number'.tr(), member.memberNo ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Member Name'.tr(), member.name ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Identity Number'.tr(),
            member.identityNo?.toString() ?? 'N/A',
          ),
          const SizedBox(height: 8),
          _buildInfoRow('Relation'.tr(), member.relation ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Class'.tr(), member.className ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Date of Birth'.tr(), member.dob ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Gender'.tr(), member.gender ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Marital Status'.tr(), member.maritalStatus ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Nationality'.tr(), member.nationality ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Occupation'.tr(), member.occupation ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Deletion Date'.tr(), member.deletionDate ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow('Deletion Reason'.tr(), member.deletionReason ?? 'N/A'),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Gross'.tr(),
            member.gross?.toStringAsFixed(2) ?? '0.00',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'VAT'.tr(),
            member.vatAmount?.toStringAsFixed(2) ?? '0.00',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Total Refund'.tr(),
            member.totalAmount?.toStringAsFixed(2) ?? '0.00',
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed: _isLoading ? null : () => _removeMember(index),
              tooltip: 'Delete'.tr(),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildActionButtons(bool isArabic, ThemeProvider themeProvider) {
    if (_hasPendingEndorsement &&
        _endorsementNo != null &&
        _endorsementNo!.isNotEmpty) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _handleEdit,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text('Edit'.tr()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _handleCancel,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text('Cancel'.tr()),
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _handleVerify,
            style: ElevatedButton.styleFrom(
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: AppColors.background,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text('Verify All'.tr()),
          ),
        ),
        if (_showSubmitButton) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text('Submit'.tr()),
            ),
          ),
        ],
      ],
    );
  }
  Widget _buildEndorsementNoRow(String value, bool hasPending) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            'Endorsement Number'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: hasPending ? AppColors.warning : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
  Future<void> _handleEdit() async {
    if (_endorsementNo == null || _endorsementNo!.isEmpty) {
      return;
    }
    if (mounted) {
      context.push(
        '/endorsements/member-deletion?policyNo=${widget.policyNo}&endorsementNo=$_endorsementNo',
      );
    }
  }
  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}