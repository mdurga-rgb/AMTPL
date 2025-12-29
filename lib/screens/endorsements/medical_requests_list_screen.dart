import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';
import '../../models/policy_model.dart';
import '../../models/endorsement_model.dart';
import '../../core/utils/app_logger.dart';
import '../../core/services/medical_service.dart';
class MedicalRequestsListScreen extends StatefulWidget {
  final String? policyNo;
  const MedicalRequestsListScreen({super.key, this.policyNo});
  @override
  State<MedicalRequestsListScreen> createState() =>
      _MedicalRequestsListScreenState();
}
class _MedicalRequestsListScreenState extends State<MedicalRequestsListScreen> {
  Policy? _policy;
  bool _isLoading = true;
  String? _error;
  final bool _isCancelling = false;
  final Map<String, bool> _cancellingEndorsements = {};
  final Map<String, bool> _loadingPremiumForEndorsements = {};
  final Map<String, bool> _showUwValidationMessage = {};
  @override
  void initState() {
    super.initState();
    _loadPolicy(refreshFromApi: true);
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final policiesProvider = Provider.of<PoliciesProvider>(context, listen: false);
    if (_policy != null && policiesProvider.policies.isNotEmpty) {
      final updatedPolicy = policiesProvider.policies.firstWhere(
        (p) => p.policyNo == widget.policyNo,
        orElse: () => Policy(),
      );
      if (updatedPolicy.policyNo != null) {
        final currentEndorsementCount = _policy!.endorsements?.length ?? 0;
        final updatedEndorsementCount = updatedPolicy.endorsements?.length ?? 0;
        if (updatedEndorsementCount != currentEndorsementCount) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _policy = updatedPolicy;
              });
            }
          });
        }
      }
    }
  }
  Future<void> _loadPolicy({bool refreshFromApi = false}) async {
    if (widget.policyNo == null || widget.policyNo!.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'Policy number is required'.tr();
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final policiesProvider =
          Provider.of<PoliciesProvider>(context, listen: false);
      if (refreshFromApi) {
        final authProvider =
            Provider.of<AuthProvider>(context, listen: false);
        final languageProvider =
            Provider.of<LanguageProvider>(context, listen: false);
        final identityNo = authProvider.currentUser?.identityNo;
        final regNo = authProvider.regNo;
        final language = languageProvider.locale.languageCode;
        if (identityNo == null || identityNo.isEmpty) {
          setState(() {
            _isLoading = false;
            _error = 'Identity number not found'.tr();
          });
          return;
        }
        final success = await policiesProvider.fetchPolicies(
          identityNo,
          regNo: regNo,
          language: language,
        );
        if (!success) {
          AppLogger.d('⚠️ [MEDICAL_REQUESTS] Failed to refresh policies from API, using cached data');
        }
      }
      final policy = policiesProvider.policies.firstWhere(
        (p) => p.policyNo == widget.policyNo,
        orElse: () => Policy(),
      );
      if (policy.policyNo == null) {
        setState(() {
          _isLoading = false;
          _error = 'Policy not found'.tr();
        });
        return;
      }
      setState(() {
        _policy = policy;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load policy: {error}'.tr(namedArgs: {'error': e.toString()});
      });
    }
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
    final isPendingKeyword = statusLower.contains('pending') || statusLower.contains('pend');
    if (!isPendingKeyword) {
      return false;
    }
    final finalStates = [
      'closed', 'clsd', 'close',
      'approved', 'approv', 'approve',
      'completed', 'complete',
      'cancelled', 'cancel', 'canc',
      'rejected', 'reject',
      'final', 'finalized', 'finalize',
    ];
    final isFinal = finalStates.any((finalState) =>
      statusLower == finalState || statusLower.contains(finalState)
    );
    return !isFinal;
  }
  Color _getEndorsementStatusColor(String? status) {
    if (status == null || status.isEmpty) {
      return AppColors.statusExpired;
    }
    final statusLower = status.toLowerCase().trim();
    switch (statusLower) {
      case 'approved':
      case 'approve':
        return AppColors.statusActive;
      case 'pending':
      case 'pend':
        return AppColors.warning;
      case 'closed':
      case 'close':
        return AppColors.statusExpired;
      case 'rejected':
      case 'reject':
        return AppColors.error;
      default:
        if (statusLower.contains('pending') || statusLower.contains('pend')) {
          return AppColors.warning;
        } else if (statusLower.contains('approved') ||
            statusLower.contains('approve')) {
          return AppColors.statusActive;
        } else if (statusLower.contains('closed') ||
            statusLower.contains('close')) {
          return AppColors.statusExpired;
        }
        return AppColors.statusExpired;
    }
  }
  Color _getUwStatusColor(String? uwStatus) {
    if (uwStatus == null || uwStatus.isEmpty) {
      return AppColors.statusExpired;
    }
    final statusLower = uwStatus.toLowerCase().trim();
    switch (statusLower) {
      case 'approved':
      case 'approve':
        return AppColors.statusActive;
      case 'pending':
      case 'pend':
        return AppColors.warning;
      case 'closed':
      case 'close':
        return AppColors.statusExpired;
      case 'rejected':
      case 'reject':
        return AppColors.error;
      default:
        if (statusLower.contains('pending') || statusLower.contains('pend')) {
          return AppColors.warning;
        } else if (statusLower.contains('approved') || statusLower.contains('approve')) {
          return AppColors.statusActive;
        } else if (statusLower.contains('closed') || statusLower.contains('close')) {
          return AppColors.statusExpired;
        }
        return AppColors.statusExpired;
    }
  }
  bool _isStatusApproved(String? status) {
    if (status == null || status.isEmpty) {
      return false;
    }
    final statusLower = status.toLowerCase().trim();
    return statusLower == 'approved' ||
        statusLower == 'approve' ||
        statusLower.contains('approved') ||
        statusLower.contains('approve');
  }
  bool _isUwStatusApproved(String? uwStatus) {
    return _isStatusApproved(uwStatus);
  }
  bool _shouldShowPayNow(Endorsement endorsement) {
    final uwApproved = _isStatusApproved(endorsement.uwStatus);
    final statusApproved = _isStatusApproved(endorsement.endorsementStatus);
    final flowType = _getMedicalEndorsementFlowType(endorsement);
    if (flowType == 'member-addition') {
      return uwApproved && !statusApproved;
    }
    final isMemberMedicalFlow = flowType == 'member-deletion' ||
        flowType == 'member-info-change';
    if (isMemberMedicalFlow && (statusApproved || uwApproved)) {
      return false;
    }
    return uwApproved;
  }
  String _getEndorsementDisplayName(Endorsement endorsement) {
    final displayNameKey = endorsement.getDisplayNameKey(_policy?.productType);
    if (displayNameKey == null) {
      return endorsement.endorsementType ?? 'N/A';
    }
    switch (displayNameKey) {
      case 'changeGeneralInfo':
        return 'Change General Info'.tr();
      case 'travelChangeGeneralInfo':
        return 'Travel Change in General Info'.tr();
      default:
        return endorsement.endorsementType ?? 'N/A';
    }
  }
  String? _getMedicalEndorsementFlowType(Endorsement endorsement) {
    final rawType = endorsement.endorsementType ?? '';
    final type = rawType.toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ').trim();
    if (type.isEmpty) return null;
    final hasMemberWord = type.contains('member') ||
        type.contains('employee') ||
        type.contains('dependent');
    final isAddition = type.contains('addition') || type.contains('add');
    if (hasMemberWord && isAddition) {
      return 'member-addition';
    }
    final isDeletion = type.contains('deletion') ||
        type.contains('delete') ||
        type.contains('removal');
    if (hasMemberWord && isDeletion) {
      return 'member-deletion';
    }
    final hasInfoChangeKeywords = type.contains('info change') ||
        type.contains('information change') ||
        type.contains('correction') ||
        type.contains('corrections') ||
        type.contains('modify') ||
        type.contains('modification');
    if (hasInfoChangeKeywords && (hasMemberWord || type.contains('correction'))) {
      return 'member-info-change';
    }
    if (type.contains('nil endorsement') || type == 'nil endorsements') {
      return 'member-info-change';
    }
    return null;
  }
  Future<void> _handleEditEndorsement(Endorsement endorsement) async {
    final endorsementNo = endorsement.endorsementno;
    final policyNo = widget.policyNo;
    if (endorsementNo == null || endorsementNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Endorsement number is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (policyNo == null || policyNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Policy number is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final flowType = _getMedicalEndorsementFlowType(endorsement);
    if (flowType == null) {
      _showEditDialog(endorsement);
      return;
    }
    try {
      switch (flowType) {
        case 'member-addition':
          final endorsementsProvider = Provider.of<EndorsementsProvider>(
            context,
            listen: false,
          );
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          final regNo = authProvider.regNo ?? '';
          if (regNo.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Registration number is required'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
            return;
          }
          final bindInfoSuccess = await endorsementsProvider.loadBindInfoEnd(
            regNo,
            policyNo,
            endorsementNo,
          );
          if (!bindInfoSuccess) {
            final errorMessage = endorsementsProvider.error ??
                'Endorsement cannot be edited'.tr();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 3),
              ),
            );
            return;
          }
          context.push(
            '/endorsements/member-addition?policyNo=$policyNo&endorsementNo=$endorsementNo&editMode=true',
          );
          break;
        case 'member-deletion':
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          final regNo = authProvider.regNo ?? '';
          if (regNo.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Registration number is required'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
            return;
          }
          final bindInfoResponse = await MedicalService.getBindInfoDeletionEnd(
            regNo: regNo,
            policyNo: policyNo,
            endorsementNo: endorsementNo,
          );
          if (!bindInfoResponse.success || bindInfoResponse.data == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  bindInfoResponse.message ?? 'Failed to load endorsement details'.tr(),
                ),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 3),
              ),
            );
            return;
          }
          if (bindInfoResponse.data!.status?.statusCode == 'F') {
            final errorMessage = bindInfoResponse.data!.status?.statusDesc ??
                'Endorsement cannot be edited'.tr();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 3),
              ),
            );
            return;
          }
          context.push(
            '/endorsements/member-deletion?policyNo=$policyNo&endorsementNo=$endorsementNo&editMode=true',
          );
          break;
        case 'member-info-change':
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          final regNo = authProvider.regNo ?? '';
          if (regNo.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Registration number is required'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
            return;
          }
          final bindInfoResponse = await MedicalService.getBindInfoCorrectionEnd(
            regNo: regNo,
            policyNo: policyNo,
            endorsementNo: endorsementNo,
          );
          if (!bindInfoResponse.success || bindInfoResponse.data == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  bindInfoResponse.message ?? 'Failed to load endorsement details'.tr(),
                ),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 3),
              ),
            );
            return;
          }
          if (bindInfoResponse.data!.status?.statusCode == 'F') {
            final errorMessage = bindInfoResponse.data!.status?.statusDesc ??
                'Endorsement cannot be edited'.tr();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 3),
              ),
            );
            return;
          }
          context.push(
            '/endorsements/member-info-change'
            '?regNo=$regNo'
            '&policyNo=$policyNo'
            '&endorsementNo=$endorsementNo'
            '&editMode=true',
          );
          break;
        default:
          _showEditDialog(endorsement);
          break;
      }
    } catch (e) {
      _showEditDialog(endorsement);
    }
  }
  void _showEditDialog(Endorsement endorsement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Request Details'.tr()),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
            children: [
              _buildDetailRow('Request Type'.tr(), _getEndorsementDisplayName(endorsement)),
              if (endorsement.endorsementno != null)
                _buildDetailRow('Endorsement Number'.tr(), endorsement.endorsementno!),
              if (endorsement.endorsementStatus != null)
                _buildDetailRow('Status'.tr(), endorsement.endorsementStatus!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close'.tr()),
          ),
        ],
      ),
    );
  }
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
  Future<void> _handlePayNow(Endorsement endorsement) async {
    if (endorsement.endorsementno == null || endorsement.endorsementno!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Endorsement number is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (widget.policyNo == null || widget.policyNo!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Policy number is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final endorsementNo = endorsement.endorsementno!;
    final policyNo = widget.policyNo!;
    setState(() {
      _loadingPremiumForEndorsements[endorsementNo] = true;
    });
    try {
      final medicalProvider = Provider.of<MedicalProvider>(context, listen: false);
      final premiumSuccess = await medicalProvider.premiumDetailsEndOnly(
        policyNo,
        endorsementNo,
      );
      if (!mounted) return;
      if (!premiumSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medicalProvider.error ?? 'Failed to get premium details'.tr(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }
      final premiumDetails = medicalProvider.premiumDetails;
      final totalPremium = premiumDetails?.premiumDetails?.totalPremium ??
          premiumDetails?.premiumDetails?.gross ??
          0.0;
      if (totalPremium <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Premium amount is not available'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final mobileNumber = authProvider.user?.mobileNo;
      final email = authProvider.user?.emailId;
      final paymentData = {
        'type': 'Endorsement',
        'lob': 'Medical',
        'policyNo': policyNo,
        'endorsementNo': endorsementNo,
        'amount': totalPremium.toString(),
        'mobileNumber': mobileNumber,
        'email': email,
      };
      if (mounted) {
        context.push('/payment', extra: paymentData);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: ${e.toString()}'.tr()),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingPremiumForEndorsements[endorsementNo] = false;
        });
      }
    }
  }
  Future<void> _showCancelConfirmation(Endorsement endorsement) async {
    if (endorsement.endorsementno == null || endorsement.endorsementno!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Endorsement number is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel Request Confirmation'.tr()),
        content: Text(
          'Are you sure you want to cancel this request?'.tr(),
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
    final endorsementNo = endorsement.endorsementno!;
    setState(() {
      _cancellingEndorsements[endorsementNo] = true;
    });
    try {
      final response = await MedicalService.cancelEndorsement(
        endorsementNo: endorsementNo,
      );
      if (!mounted) return;
      if (response.success && response.data != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data?.statusDesc ?? 'Endorsement cancelled successfully'.tr(),
            ),
            backgroundColor: AppColors.success,
          ),
        );
        await _loadPolicy(refreshFromApi: true);
        final policiesProvider = Provider.of<PoliciesProvider>(context, listen: false);
        final endorsementsProvider = Provider.of<EndorsementsProvider>(context, listen: false);
        endorsementsProvider.setPolicies(policiesProvider.policies);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data?.statusDesc ?? response.message ?? 'Failed to cancel endorsement'.tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: ${e.toString()}'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cancellingEndorsements[endorsementNo] = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, PoliciesProvider>(
      builder: (context, languageProvider, themeProvider, policiesProvider, child) {
        if (_policy != null && policiesProvider.policies.isNotEmpty) {
          final updatedPolicy = policiesProvider.policies.firstWhere(
            (p) => p.policyNo == widget.policyNo,
            orElse: () => Policy(),
          );
          if (updatedPolicy.policyNo != null) {
            final currentEndorsementCount = _policy!.endorsements?.length ?? 0;
            final updatedEndorsementCount = updatedPolicy.endorsements?.length ?? 0;
            if (updatedEndorsementCount != currentEndorsementCount ||
                updatedPolicy.endorsements != _policy!.endorsements) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _policy = updatedPolicy;
                  });
                }
              });
            }
          }
        }
        final isArabic = languageProvider.locale.languageCode == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Requests'.tr()),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: AppColors.background,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  context.go('/policies');
                },
              ),
            ),
            body: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: themeProvider.primaryColor,
                    ),
                  )
                : _error != null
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
                              _error!,
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadPolicy,
                              child: Text('Retry'.tr()),
                            ),
                          ],
                        ),
                      )
                    : _policy == null ||
                            _policy!.endorsements == null ||
                            _policy!.endorsements!.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 64,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No requests found'.tr(),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'There are no requests for this policy.'.tr(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadPolicy,
                            color: themeProvider.primaryColor,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _policy!.endorsements!.length,
                              itemBuilder: (context, index) {
                                final endorsement =
                                    _policy!.endorsements![index];
                                final endorsementNo = endorsement.endorsementno ?? '';
                                final isPending =
                                    _isPending(endorsement.endorsementStatus) == true;
                                final flowType =
                                    _getMedicalEndorsementFlowType(endorsement);
                                final isMemberAddition =
                                    flowType == 'member-addition';
                                final uwApproved =
                                    _isStatusApproved(endorsement.uwStatus);
                                final shouldShowPayNow =
                                    _shouldShowPayNow(endorsement);
                                final shouldShowEdit = isPending &&
                                    !(isMemberAddition && uwApproved);
                                final isCancellingThis = _cancellingEndorsements[endorsementNo] ?? false;
                                final statusColor =
                                    _getEndorsementStatusColor(
                                        endorsement.endorsementStatus);
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.border,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        RtlHelper.getCrossAxisAlignment(
                                      context,
                                    ),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              RtlHelper.getCrossAxisAlignment(
                                            context,
                                          ),
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        RtlHelper
                                                            .getCrossAxisAlignment(
                                                      context,
                                                    ),
                                                    children: [
                                                      Text(
                                                        _getEndorsementDisplayName(
                                                          endorsement,
                                                        ),
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleMedium
                                                            ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                      ),
                                                      if (endorsement
                                                              .endorsementno !=
                                                          null) ...[
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        Text(
                                                          '${'Endorsement Number'.tr()}: ${endorsement.endorsementno}',
                                                          style: Theme.of(
                                                            context,
                                                          )
                                                              .textTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                                color: AppColors
                                                                    .textSecondary,
                                                              ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                                Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 12,
                                                        vertical: 6,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: statusColor
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                          8,
                                                        ),
                                                        border: Border.all(
                                                          color: statusColor
                                                              .withOpacity(0.3),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        endorsement
                                                                .endorsementStatus ??
                                                            'N/A',
                                                        style: TextStyle(
                                                          color: statusColor,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    if (endorsement.uwStatus != null) ...[
                                                      const SizedBox(width: 4),
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .symmetric(
                                                          horizontal: 8,
                                                          vertical: 6,
                                                        ),
                                                        decoration: BoxDecoration(
                                                          color: _getUwStatusColor(
                                                            endorsement.uwStatus,
                                                          ).withOpacity(0.1),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                            8,
                                                          ),
                                                          border: Border.all(
                                                            color: _getUwStatusColor(
                                                              endorsement.uwStatus,
                                                            ).withOpacity(0.3),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'UW: ${endorsement.uwStatus}',
                                                          style: TextStyle(
                                                            color: _getUwStatusColor(
                                                              endorsement.uwStatus,
                                                            ),
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (shouldShowPayNow) ...[
                                        Divider(
                                          height: 1,
                                          color: AppColors.border,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton.icon(
                                              onPressed: (_loadingPremiumForEndorsements[endorsementNo] ?? false)
                                                  ? null
                                                  : () => _handlePayNow(endorsement),
                                              icon: (_loadingPremiumForEndorsements[endorsementNo] ?? false)
                                                  ? SizedBox(
                                                      width: 18,
                                                      height: 18,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : const Icon(Icons.payment, size: 18),
                                              label: Text(
                                                'Pay Now'.tr(),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.success,
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                disabledBackgroundColor: AppColors.success.withOpacity(0.6),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (shouldShowEdit) ...[
                                        Divider(
                                          height: 1,
                                          color: AppColors.border,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              OutlinedButton.icon(
                                                onPressed: () =>
                                                    _handleEditEndorsement(
                                                  endorsement,
                                                ),
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                  size: 18,
                                                ),
                                                label: Text('Edit'.tr()),
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor:
                                                      themeProvider.primaryColor,
                                                  side: BorderSide(
                                                    color: themeProvider
                                                        .primaryColor,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              OutlinedButton.icon(
                                                onPressed: isCancellingThis
                                                    ? null
                                                    : () =>
                                                        _showCancelConfirmation(
                                                          endorsement,
                                                        ),
                                                icon: isCancellingThis
                                                    ? SizedBox(
                                                        width: 18,
                                                        height: 18,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: AppColors.error,
                                                        ),
                                                      )
                                                    : const Icon(
                                                        Icons.cancel_outlined,
                                                        size: 18,
                                                      ),
                                                label: Text('Cancel'.tr()),
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor:
                                                      AppColors.error,
                                                  side: BorderSide(
                                                    color: isCancellingThis
                                                        ? AppColors.error
                                                            .withOpacity(0.5)
                                                        : AppColors.error,
                                                  ),
                                                  disabledForegroundColor:
                                                      AppColors.error
                                                          .withOpacity(0.5),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      if (_showUwValidationMessage[endorsementNo] == true &&
                                          flowType == 'member-info-change') ...[
                                        Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Text(
                                            'Endorsement Already Submitted and Sent for UW Approval'.tr(),
                                            style: TextStyle(
                                              color: AppColors.error,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        );
      },
    );
  }
}