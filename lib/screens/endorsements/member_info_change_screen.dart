import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import '../../core/providers/member_info_change_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/services/medical_service.dart';
import '../../models/medical/medical_endorsement_models.dart';
import '../../core/utils/app_logger.dart';
import '../../models/medical/medical_bind_info_response.dart' show CityItem;
import '../../models/policy_model.dart';
import '../../config/theme.dart';
import 'package:flutter/services.dart';
import '../medical/download_helper_stub.dart'
    if (dart.library.html) '../medical/download_helper_web.dart'
    as download_helper;
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
class MemberInfoChangeScreen extends StatefulWidget {
  final String? regNo;
  final String? policyNo;
  final String? endorsementNo;
  final String? uwStatus;
  final bool isNewFlow;
  const MemberInfoChangeScreen({
    super.key,
    this.regNo,
    this.policyNo,
    this.endorsementNo,
    this.uwStatus,
    this.isNewFlow = false,
  });
  @override
  State<MemberInfoChangeScreen> createState() => _MemberInfoChangeScreenState();
}
class _MemberInfoChangeScreenState extends State<MemberInfoChangeScreen> {
  final _memberNumberController = TextEditingController();
  final _identityNumberController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isInitialized = false;
  String? _endoMemInfoBulkUrl;
  bool _isBorderToIqama = false;
  bool _isAlreadySubmittedForUW = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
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
  bool _isPending(String? status) {
    if (status == null || status.isEmpty) {
      return false;
    }
    final statusLower = status.toLowerCase().trim();
    return statusLower.contains('pending') || statusLower.contains('pend');
  }
  Future<void> _initialize() async {
    final endorsementNo = widget.endorsementNo ?? '';
    final provider = Provider.of<MemberInfoChangeProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final endorsementsProvider = Provider.of<EndorsementsProvider>(
      context,
      listen: false,
    );
    final regNo = widget.regNo ?? authProvider.regNo ?? '';
    final policyNo = widget.policyNo ?? '';
    final isEditFlow = endorsementNo.isNotEmpty && !widget.isNewFlow;
    if (endorsementNo.isEmpty || widget.isNewFlow) {
      if (regNo.isEmpty || policyNo.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Missing required information: RegNo or PolicyNo'.tr(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
          NavigationHelper.safePop(context);
        }
        return;
      }
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Invalid policy number'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
          NavigationHelper.safePop(context);
        }
        return;
      }
      final policiesProvider = Provider.of<PoliciesProvider>(
        context,
        listen: false,
      );
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      final identityNo = authProvider.currentUser?.identityNo;
      final regNoForFetch = authProvider.regNo;
      final language = languageProvider.locale.languageCode;
      if (identityNo != null && identityNo.isNotEmpty) {
        await policiesProvider.fetchPolicies(
          identityNo,
          regNo: regNoForFetch,
          language: language,
        );
        endorsementsProvider.setPolicies(policiesProvider.policies);
      }
      if (endorsementsProvider.hasPendingEndorsementByPolicyNo(policyNo)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Another endorsement is pending for this policy'.tr(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
          NavigationHelper.safePop(context);
        }
        return;
      }
      if (mounted) {
        setState(() {
          _isInitialized = false;
        });
      }
      if (widget.isNewFlow) {
        provider.clearMembers();
      }
      final addEndorsementResponse = await MedicalService.addNewEndorsement(
        regNo: regNo,
        policyNo: policyNoInt,
        endorsementType: 'Nil Endorsements',
        remarks: null,
        endorsementNo: null,
      );
      if (!addEndorsementResponse.success ||
          addEndorsementResponse.data == null ||
          !addEndorsementResponse.data!.isSuccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                addEndorsementResponse.data?.status?.statusDesc ??
                    addEndorsementResponse.message ??
                    'Failed to create endorsement',
              ),
              backgroundColor: AppColors.error,
            ),
          );
          NavigationHelper.safePop(context);
        }
        return;
      }
      final newEndorsementNo = addEndorsementResponse.data!.endorsementNo;
      if (newEndorsementNo == null || newEndorsementNo.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Endorsement number is missing'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
          NavigationHelper.safePop(context);
        }
        return;
      }
      _endoMemInfoBulkUrl = addEndorsementResponse.data!.endoMemInfoBulkUrL;
      try {
        final policiesProvider = Provider.of<PoliciesProvider>(
          context,
          listen: false,
        );
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        final identityNo = authProvider.currentUser?.identityNo;
        final regNoForRefresh = authProvider.regNo;
        final language = languageProvider.locale.languageCode;
        if (identityNo != null && identityNo.isNotEmpty) {
          AppLogger.d(
            '🔄 [MEMBER_INFO_CHANGE] Refreshing policies after endorsement creation...',
          );
          await policiesProvider.fetchPolicies(
            identityNo,
            regNo: regNoForRefresh,
            language: language,
          );
          AppLogger.d('✅ [MEMBER_INFO_CHANGE] Policies refreshed successfully');
        }
      } catch (e) {
        AppLogger.d('❌ [MEMBER_INFO_CHANGE] Error refreshing policies: $e');
      }
      provider.initialize(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: newEndorsementNo,
      );
    } else {
      if (regNo.isEmpty || policyNo.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Missing required information: RegNo or PolicyNo'.tr(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
          NavigationHelper.safePop(context);
        }
        return;
      }
      final policyNoInt = int.tryParse(policyNo);
      if (policyNoInt == null || policyNoInt == 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Invalid policy number'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
          NavigationHelper.safePop(context);
        }
        return;
      }
      _endoMemInfoBulkUrl ??= endorsementsProvider.endoMemInfoBulkUrl;
      provider.initialize(
        regNo: regNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
      );
    }
    final success = await provider.loadBindInfoCorrectionEnd();
    if (!success && mounted) {
      final errorMessage = provider.error ?? 'Failed to load data';
      setState(() {
        _isAlreadySubmittedForUW = true;
        _isInitialized = true;
      });
      return;
    } else if (success &&
        mounted &&
        isEditFlow &&
        provider.employeeList != null &&
        provider.employeeList!.isNotEmpty) {
      try {
        provider.clearMembers();
        final membersWithMemberNo =
            provider.employeeList!
                .where((e) => e.memberNo != null && e.memberNo!.isNotEmpty)
                .map(
                  (e) => MemberCorrectionItem(
                    memberNo: e.memberNo,
                    sno: e.sno ?? 1,
                  ),
                )
                .toList();
        if (membersWithMemberNo.isNotEmpty) {
          final bulkSuccess = await provider.getBulkMembers(
            membersWithMemberNo,
          );
          if (!bulkSuccess && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  provider.error ?? 'Failed to load existing members',
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
        final membersWithIdentityOnly = provider.employeeList!.where(
          (e) =>
              (e.memberNo == null || e.memberNo!.isEmpty) &&
              e.identityNo != null,
        );
        for (final emp in membersWithIdentityOnly) {
          if (!mounted) break;
          await provider.getMemberByIdentity(emp.identityNo.toString());
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${'Failed to pre-load members'.tr()}: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }
  @override
  void dispose() {
    _memberNumberController.dispose();
    _identityNumberController.dispose();
    super.dispose();
  }
  Future<void> _searchMemberByIdentity() async {
    if (_identityNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter an identity number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final provider = Provider.of<MemberInfoChangeProvider>(
      context,
      listen: false,
    );
    final identityNo = _identityNumberController.text.trim();
    final isDuplicateIdentity = provider.selectedMembers.any(
      (m) => m.identityNo != null && m.identityNo.toString() == identityNo,
    );
    if (isDuplicateIdentity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Member with this identity number is already added'.tr(),
          ),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(identityNo)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Identity number must contain only digits'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final success = await provider.getMemberByIdentity(identityNo);
    if (success && mounted) {
      _identityNumberController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Member added successfully'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to get member details'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<void> _searchMember() async {
    if (_memberNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a member number'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final provider = Provider.of<MemberInfoChangeProvider>(
      context,
      listen: false,
    );
    final memberNo = _memberNumberController.text.trim();
    final alreadyAdded = provider.selectedMembers.any(
      (m) => m.memberNo != null && m.memberNo == memberNo,
    );
    if (alreadyAdded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Member is already added'.tr()),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    final employee = provider.searchMemberByNumber(memberNo);
    if (employee == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member not found in employee list'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    final success = await provider.getSingleMember(memberNo);
    if (success && mounted) {
      _memberNumberController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Member added successfully'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to get member details'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<void> _downloadTemplate(BuildContext context) async {
    try {
      String? templateUrl = _endoMemInfoBulkUrl;
      if (templateUrl == null || templateUrl.isEmpty) {
        final endorsementsProvider = Provider.of<EndorsementsProvider>(
          context,
          listen: false,
        );
        templateUrl = endorsementsProvider.endoMemInfoBulkUrl;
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
        await download_helper.DownloadHelper.downloadFromUrl(
          templateUrl!,
          'CorrectionEndorsement.xlsx',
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
  Future<void> _uploadBulkFile() async {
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
          bytes = await fileObj.readAsBytes();
        } else {
          throw Exception('File path not available');
        }
      }
      if (bytes == null) {
        throw Exception('File bytes not available');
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
        final cellValue = headerRow[i]?.toString().trim().toLowerCase() ?? '';
        if (cellValue.isNotEmpty) {
          headerMap[cellValue] = i;
        }
      }
      int? memberNoCol = _findColumn(headerMap, [
        'member no',
        'memberno',
        'member number',
        'membernumber',
        'employee no',
        'employeeno',
        'employee number',
        'employeenumber',
      ]);
      if (memberNoCol == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('MemberNo column not found in Excel file'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final memberNumbers = <String>[];
      for (int rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
        final row = sheet.rows[rowIndex];
        if (row.isEmpty) continue;
        final memberNoStr =
            (memberNoCol < row.length
                ? row[memberNoCol]?.toString().trim()
                : null) ??
            '';
        if (memberNoStr.isNotEmpty) {
          memberNumbers.add(memberNoStr);
        }
      }
      if (memberNumbers.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No member numbers found in Excel file'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final memberList =
          memberNumbers.map((memberNo) {
            return MemberCorrectionItem(memberNo: memberNo, sno: 1);
          }).toList();
      final provider = Provider.of<MemberInfoChangeProvider>(
        context,
        listen: false,
      );
      final success = await provider.getBulkMembers(memberList);
      if (success && mounted) {
        final addedCount = provider.lastAddedCount;
        final duplicateCount = provider.lastDuplicateCount;
        if (addedCount > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$addedCount ${'members added successfully'.tr()}'),
              backgroundColor: AppColors.success,
            ),
          );
        }
        if (duplicateCount > 0) {
          final duplicateMessage =
              provider.duplicateMessage ??
              'Skipped $duplicateCount duplicate member(s) by identity';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(duplicateMessage),
              backgroundColor: AppColors.warning,
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to get bulk members'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'Error uploading file:'.tr()} $e'),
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
  Future<void> _verifyMembers() async {
    final provider = Provider.of<MemberInfoChangeProvider>(
      context,
      listen: false,
    );
    if (provider.selectedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please add at least one member'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final success = await provider.verifyMembers(
      isBorderToIqama: _isBorderToIqama,
    );
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.isVerified
                ? 'Members verified successfully'
                : 'Verification completed with some errors. Please check member details.',
          ),
          backgroundColor:
              provider.isVerified ? AppColors.success : AppColors.warning,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to verify members'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<void> _submitEndorsement() async {
    final provider = Provider.of<MemberInfoChangeProvider>(
      context,
      listen: false,
    );
    if (provider.selectedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please add at least one member'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!provider.isVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please verify members before submitting'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final success = await provider.submitEndorsement(
      isBorderToIqama: _isBorderToIqama,
    );
    if (success && mounted) {
      try {
        final policiesProvider = Provider.of<PoliciesProvider>(
          context,
          listen: false,
        );
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        final endorsementsProvider = Provider.of<EndorsementsProvider>(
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
          '❌ [MEMBER_INFO_CHANGE] Error refreshing policies after submission: $e',
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Endorsement submitted successfully'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
      final policyNo = widget.policyNo ?? provider.policyNo ?? '';
      if (mounted) {
        context.push('/endorsements/medical-requests?policyNo=$policyNo');
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to submit endorsement'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isArabic = languageProvider.locale.languageCode == 'ar';
    return Directionality(
      textDirection: languageProvider.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          actions: const [LanguageToggleButton()],
          leading: IconButton(
            icon: Icon(
              RtlHelper.getRtlIcon(
                context,
                Icons.arrow_back_ios,
                Icons.arrow_forward_ios,
              ),
            ),
            onPressed: () => NavigationHelper.safePop(context),
          ),
          title: Text(
            'Member Info Change'.tr(),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body:
            !_isInitialized
                ? const Center(child: CircularProgressIndicator())
                : _isAlreadySubmittedForUW
                ? Consumer<MemberInfoChangeProvider>(
                  builder: (context, provider, child) {
                    final errorMessage =
                        provider.error ?? 'Endorsement cannot be edited'.tr();
                    return Center(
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
                              errorMessage,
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
                    );
                  },
                )
                : Consumer<MemberInfoChangeProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading &&
                        provider.selectedMembers.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final screenWidth = MediaQuery.of(context).size.width;
                    final isMobile = screenWidth < 600;
                    final padding = isMobile ? 16.0 : 24.0;
                    final sectionSpacing = isMobile ? 16.0 : 24.0;
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(padding),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPolicyDetailsSection(
                              context,
                              provider,
                              isArabic,
                            ),
                            SizedBox(height: sectionSpacing),
                            _buildSearchSection(context, provider, isArabic),
                            SizedBox(height: sectionSpacing),
                            if (provider.selectedMembers.isNotEmpty) ...[
                              _buildMembersSection(context, provider, isArabic),
                              SizedBox(height: sectionSpacing),
                              Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: CheckboxListTile(
                                  title: Text(
                                    'Is Border to Iqama'.tr(),
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  value: _isBorderToIqama,
                                  onChanged: (value) {
                                    setState(() {
                                      _isBorderToIqama = value ?? false;
                                    });
                                  },
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  activeColor: AppColors.primary,
                                ),
                              ),
                              SizedBox(height: sectionSpacing),
                            ],
                            if (provider.selectedMembers.isNotEmpty) ...[
                              _buildActionButtons(context, provider, isArabic),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
      ),
    );
  }
  Widget _buildPolicyDetailsSection(
    BuildContext context,
    MemberInfoChangeProvider provider,
    bool isArabic,
  ) {
    final endDetails = provider.bindInfoData?.endDetails;
    Policy? policy;
    try {
      final policiesProvider = Provider.of<PoliciesProvider>(
        context,
        listen: false,
      );
      final policyNoForLookup =
          endDetails?.policyNo?.toString() ?? widget.policyNo;
      if (policyNoForLookup != null && policyNoForLookup.isNotEmpty) {
        policy = policiesProvider.policies.firstWhere(
          (p) => p.policyNo == policyNoForLookup,
          orElse: () => Policy(policyNo: policyNoForLookup),
        );
      }
    } catch (_) {
      policy = null;
    }
    final policyNumberText =
        endDetails?.policyNo?.toString() ??
        policy?.policyNo ??
        widget.policyNo ??
        'N/A';
    final inceptionDateText =
        endDetails?.policyFromDate ?? policy?.fromDate ?? 'N/A';
    final expiryDateText =
        endDetails?.policyExpiryDate ?? policy?.toDate ?? 'N/A';
    final endorsementNumberText =
        endDetails?.endorsementNo ??
        provider.endorsementNo ??
        widget.endorsementNo ??
        'N/A';
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final cardPadding = isMobile ? 16.0 : 24.0;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.policy, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  'Policy Details'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Policy Number'.tr(), policyNumberText),
            const SizedBox(height: 12),
            _buildInfoRow('Inception Date'.tr(), inceptionDateText),
            const SizedBox(height: 12),
            _buildInfoRow('Expiry Date'.tr(), expiryDateText),
            const SizedBox(height: 12),
            _buildInfoRow('Endorsement Number'.tr(), endorsementNumberText),
          ],
        ),
      ),
    );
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
  Widget _buildSearchSection(
    BuildContext context,
    MemberInfoChangeProvider provider,
    bool isArabic,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 960;
    final cardPadding = isMobile ? 16.0 : 24.0;
    final sectionSpacing = isMobile ? 16.0 : 24.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person_search, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Text(
                      'Individual Member Search'.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (isMobile) ...[
                  TextFormField(
                    controller: _identityNumberController,
                    decoration: InputDecoration(
                      labelText: 'Identity Number'.tr(),
                      hintText: 'Enter identity number'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.badge),
                    ),
                    keyboardType: TextInputType.number,
                    onFieldSubmitted: (_) => _searchMemberByIdentity(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed:
                          provider.isLoading ? null : _searchMemberByIdentity,
                      icon:
                          provider.isLoading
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
                              : const Icon(Icons.search),
                      label: Text('Get Member'.tr()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _identityNumberController,
                          decoration: InputDecoration(
                            labelText: 'Identity Number'.tr(),
                            hintText: 'Enter identity number'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.badge),
                          ),
                          keyboardType: TextInputType.number,
                          onFieldSubmitted: (_) => _searchMemberByIdentity(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed:
                              provider.isLoading
                                  ? null
                                  : _searchMemberByIdentity,
                          icon:
                              provider.isLoading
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
                                  : const Icon(Icons.search),
                          label: Text('Get Member'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        SizedBox(height: sectionSpacing),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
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
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (isMobile) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          provider.isLoading
                              ? null
                              : () => _downloadTemplate(context),
                      icon: const Icon(Icons.download),
                      label: Text('Download Template'.tr()),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: provider.isLoading ? null : _uploadBulkFile,
                      icon:
                          provider.isLoading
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
                              : const Icon(Icons.upload_file),
                      label: Text('Choose File'.tr()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              provider.isLoading
                                  ? null
                                  : () => _downloadTemplate(context),
                          icon: const Icon(Icons.download),
                          label: Text('Download Template'.tr()),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              provider.isLoading ? null : _uploadBulkFile,
                          icon:
                              provider.isLoading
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
                                  : const Icon(Icons.upload_file),
                          label: Text('Choose File'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildMembersSection(
    BuildContext context,
    MemberInfoChangeProvider provider,
    bool isArabic,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Member Info Change'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${provider.selectedMembers.length} ${'members'.tr()}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed:
                          provider.isLoading
                              ? null
                              : () async {
                                if (provider.selectedMembers.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'No members to remove'.tr(),
                                      ),
                                      backgroundColor: AppColors.warning,
                                    ),
                                  );
                                  return;
                                }
                                final success =
                                    await provider.removeAllMembersWithApi();
                                if (!mounted) return;
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'All members removed successfully'.tr(),
                                      ),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        provider.error ??
                                            'Failed to remove members'.tr(),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              },
                      icon:
                          provider.isLoading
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
                        style: TextStyle(color: AppColors.error),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...provider.selectedMembers.map((member) {
              return _buildMemberCard(context, member, provider, isArabic);
            }),
          ],
        ),
      ),
    );
  }
  Widget _buildMemberCard(
    BuildContext context,
    MemberCorrectionItem member,
    MemberInfoChangeProvider provider,
    bool isArabic,
  ) {
    bool isMemberVerified = member.isVerified == true;
    if (!isMemberVerified) {
      try {
        final matchedEmployee = provider.employeeList?.firstWhere(
          (e) =>
              (member.memberNo != null && member.memberNo == e.memberNo) ||
              (member.sno != null && member.sno == e.sno),
        );
        if (matchedEmployee?.isVerified == true) {
          isMemberVerified = true;
        }
      } catch (_) {}
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name ?? 'N/A',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${'Member No'.tr()}: ${member.memberNo ?? 'N/A'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (member.identityNo != null)
                        Text(
                          '${'Identity No'.tr()}: ${member.identityNo}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      if (member.memberType != null)
                        Text(
                          '${'Member Type'.tr()}: ${member.memberType}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: AppColors.primary),
                      onPressed: () async {
                        await _showEditMemberBottomSheet(
                          context,
                          member,
                          provider,
                          isArabic,
                        );
                      },
                    ),
                    IconButton(
                      icon:
                          provider.isLoading
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.error,
                                  ),
                                ),
                              )
                              : const Icon(
                                Icons.delete,
                                color: AppColors.error,
                              ),
                      onPressed:
                          provider.isLoading
                              ? null
                              : () async {
                                final identifier =
                                    member.memberNo ??
                                    member.identityNo?.toString() ??
                                    '';
                                if (identifier.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Member identifier is missing'.tr(),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                                final success = await provider
                                    .removeMemberWithApi(identifier);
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
                                        provider.error ??
                                            'Failed to remove member'.tr(),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              },
                    ),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(
                    isMemberVerified ? Icons.check_circle : Icons.error,
                    color:
                        isMemberVerified ? AppColors.success : AppColors.error,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isMemberVerified
                        ? ('Verified'.tr())
                        : ('Not Verified'.tr()),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color:
                          isMemberVerified
                              ? AppColors.success
                              : AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildActionButtons(
    BuildContext context,
    MemberInfoChangeProvider provider,
    bool isArabic,
  ) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: provider.isLoading ? null : _verifyMembers,
            icon: const Icon(Icons.verified),
            label: Text('Verify'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                (provider.isLoading || !provider.isVerified)
                    ? null
                    : _submitEndorsement,
            icon: const Icon(Icons.send),
            label: Text('Submit'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
  Future<void> _showEditMemberBottomSheet(
    BuildContext context,
    MemberCorrectionItem member,
    MemberInfoChangeProvider provider,
    bool isArabic,
  ) async {
    final dropdownReady = await provider.ensureDropdownDataLoaded();
    if (!dropdownReady && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load dropdown data. Please try again.'.tr()),
          backgroundColor: AppColors.warning,
        ),
      );
    }
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final nameController = TextEditingController(text: member.name ?? '');
    final identityController = TextEditingController(
      text: member.identityNo?.toString() ?? '',
    );
    final mobileController = TextEditingController(
      text: member.mobileNumber ?? '',
    );
    final formKey = GlobalKey<FormState>();
    final wasVerified = member.isVerified == true;
    final occupationsFromProvider = provider.occupations ?? const [];
    final citiesFromProvider = provider.cities ?? const [];
    CityItem? initialCity;
    final memberCityCode = member.cityCode?.toString();
    if (memberCityCode != null && citiesFromProvider.isNotEmpty) {
      initialCity = citiesFromProvider.firstWhere(
        (c) => c.cityCode == memberCityCode,
        orElse: () => citiesFromProvider.first,
      );
    }
    CCHIOccupationItem? initialOccupation;
    final memberOccCode = member.occupationCode?.toString();
    if (memberOccCode != null && occupationsFromProvider.isNotEmpty) {
      initialOccupation = occupationsFromProvider.firstWhere(
        (o) => o.occuCode == memberOccCode,
        orElse: () => occupationsFromProvider.first,
      );
    }
    var selectedOccupation = initialOccupation;
    var occupationSearchQuery = '';
    var selectedCity = initialCity;
    var citySearchQuery = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (statefulContext, setState) {
            final bottomSheetProvider = Provider.of<MemberInfoChangeProvider>(
              statefulContext,
            );
            final occupations = bottomSheetProvider.occupations ?? const [];
            final cities = bottomSheetProvider.cities ?? const [];
            String occupationLabel(CCHIOccupationItem o) {
              final desc = o.occupationDesc?.trim();
              if (desc != null && desc.isNotEmpty) return desc;
              final code = o.occuCode?.trim();
              return code != null && code.isNotEmpty ? code : 'Occupation'.tr();
            }
            String cityLabel(CityItem c) {
              final cityEn = c.cityNameEn.trim();
              final cityAr = c.cityNameAr?.trim();
              final regEn = c.regDescEn?.trim();
              final regAr = c.regDescAr?.trim();
              if (isArabic) {
                if (cityAr != null && cityAr.isNotEmpty) return cityAr;
                if (regAr != null && regAr.isNotEmpty) return regAr;
                if (cityEn.isNotEmpty) return cityEn;
              } else {
                if (cityEn.isNotEmpty) return cityEn;
                if (regEn != null && regEn.isNotEmpty) return regEn;
                if (cityAr != null && cityAr.isNotEmpty) return cityAr;
              }
              return c.cityCode;
            }
            List<CCHIOccupationItem> filteredOccupations = occupations;
            if (occupationSearchQuery.trim().isNotEmpty &&
                occupations.isNotEmpty) {
              final query = occupationSearchQuery.trim().toLowerCase();
              filteredOccupations =
                  occupations.where((o) {
                    final desc = o.occupationDesc?.toLowerCase() ?? '';
                    final code = o.occuCode?.toLowerCase() ?? '';
                    return desc.contains(query) || code.contains(query);
                  }).toList();
            }
            if (selectedOccupation != null) {
              final currentOcc = selectedOccupation!;
              final currentOccCode = currentOcc.occuCode;
              if (filteredOccupations.every(
                (o) => o.occuCode != currentOccCode,
              )) {
                filteredOccupations = [currentOcc, ...filteredOccupations];
              }
            }
            List<CityItem> filteredCities = cities;
            if (citySearchQuery.trim().isNotEmpty && cities.isNotEmpty) {
              final query = citySearchQuery.trim().toLowerCase();
              filteredCities =
                  cities.where((c) {
                    final cityEn = c.cityNameEn.toLowerCase();
                    final cityAr = c.cityNameAr?.toLowerCase() ?? '';
                    final regEn = c.regDescEn?.toLowerCase() ?? '';
                    final regAr = c.regDescAr?.toLowerCase() ?? '';
                    final cityCode = c.cityCode.toLowerCase();
                    return cityEn.contains(query) ||
                        cityAr.contains(query) ||
                        regEn.contains(query) ||
                        regAr.contains(query) ||
                        cityCode.contains(query);
                  }).toList();
            }
            if (selectedCity != null) {
              final currentCity = selectedCity!;
              final currentCityCode = currentCity.cityCode;
              if (filteredCities.every((c) => c.cityCode != currentCityCode)) {
                filteredCities = [currentCity, ...filteredCities];
              }
            }
            return Directionality(
              textDirection: languageProvider.textDirection,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom:
                      MediaQuery.of(bottomSheetContext).viewInsets.bottom + 16,
                ),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Edit Member'.tr(),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed:
                                  () => Navigator.of(bottomSheetContext).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: 'Member Name'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'This field is required'.tr();
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: identityController,
                          decoration: InputDecoration(
                            labelText: 'Identity Number'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) {
                              return 'This field is required'.tr();
                            }
                            if (!RegExp(r'^\d+$').hasMatch(text)) {
                              return 'Identity number must contain only digits'
                                  .tr();
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: mobileController,
                          decoration: InputDecoration(
                            labelText: 'Mobile Number'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) {
                              return 'This field is required'.tr();
                            }
                            if (!RegExp(r'^\d+$').hasMatch(text)) {
                              return 'Mobile number must contain only digits'
                                  .tr();
                            }
                            if (text.length != 10) {
                              return 'Mobile number must be exactly 10 digits'
                                  .tr();
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        if (occupations.isNotEmpty) ...[
                          TextField(
                            decoration: InputDecoration(
                              labelText: 'Search occupation'.tr(),
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                occupationSearchQuery = value;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                        DropdownButtonFormField<CCHIOccupationItem>(
                          initialValue: selectedOccupation,
                          items:
                              filteredOccupations.isEmpty
                                  ? const []
                                  : filteredOccupations
                                      .map(
                                        (o) => DropdownMenuItem<
                                          CCHIOccupationItem
                                        >(
                                          value: o,
                                          child: Text(occupationLabel(o)),
                                        ),
                                      )
                                      .toList(),
                          decoration: InputDecoration(
                            labelText: 'Occupation'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          hint: Text(
                            occupations.isEmpty
                                ? 'Occupation list unavailable'.tr()
                                : filteredOccupations.isEmpty
                                ? 'No occupations match search'.tr()
                                : 'Select occupation'.tr(),
                          ),
                          disabledHint: Text(
                            'Occupation list unavailable'.tr(),
                          ),
                          onChanged:
                              occupations.isEmpty
                                  ? null
                                  : (value) {
                                    setState(() {
                                      selectedOccupation = value;
                                    });
                                  },
                        ),
                        const SizedBox(height: 12),
                        if (cities.isNotEmpty) ...[
                          TextField(
                            decoration: InputDecoration(
                              labelText: 'Search city'.tr(),
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                citySearchQuery = value;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                        DropdownButtonFormField<CityItem>(
                          initialValue: selectedCity,
                          items:
                              filteredCities.isEmpty
                                  ? const []
                                  : filteredCities
                                      .map(
                                        (c) => DropdownMenuItem<CityItem>(
                                          value: c,
                                          child: Text(cityLabel(c)),
                                        ),
                                      )
                                      .toList(),
                          decoration: InputDecoration(
                            labelText: 'City'.tr(),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          hint: Text(
                            cities.isEmpty
                                ? 'City list unavailable'.tr()
                                : filteredCities.isEmpty
                                ? 'No cities match search'.tr()
                                : 'Select city'.tr(),
                          ),
                          disabledHint: Text('City list unavailable'.tr()),
                          onChanged:
                              cities.isEmpty
                                  ? null
                                  : (value) {
                                    setState(() {
                                      selectedCity = value;
                                    });
                                  },
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }
                              final updated = member.copyWith(
                                name: nameController.text.trim(),
                                identityNo: int.tryParse(
                                  identityController.text.trim(),
                                ),
                                mobileNumber: mobileController.text.trim(),
                                occupation: selectedOccupation?.occupationDesc,
                                occupationCode:
                                    (selectedOccupation?.occuCode?.isNotEmpty ??
                                            false)
                                        ? int.tryParse(
                                          selectedOccupation!.occuCode!,
                                        )
                                        : member.occupationCode,
                                isOccupationExist: selectedOccupation != null,
                                city:
                                    selectedCity != null
                                        ? cityLabel(selectedCity!)
                                        : member.city,
                                cityCode:
                                    (selectedCity?.cityCode.isNotEmpty ?? false)
                                        ? int.tryParse(selectedCity!.cityCode)
                                        : member.cityCode,
                                isCityExist: selectedCity != null,
                              );
                              bottomSheetProvider.updateMember(updated);
                              if (wasVerified) {
                                final success = await bottomSheetProvider
                                    .verifySingleMember(updated);
                                if (!bottomSheetContext.mounted) return;
                                if (!success) {
                                  ScaffoldMessenger.of(
                                    bottomSheetContext,
                                  ).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        bottomSheetProvider.error ??
                                            'Failed to verify member'.tr(),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                              }
                              if (!bottomSheetContext.mounted) return;
                              Navigator.of(bottomSheetContext).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text('Save'.tr()),
                          ),
                        ),
                        TextButton(
                          onPressed:
                              () => Navigator.of(bottomSheetContext).pop(),
                          child: Text('Cancel'.tr()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}