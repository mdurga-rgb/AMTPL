import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';
import '../../models/policy_model.dart';
import '../../models/endorsement_model.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class PolicyDetailsSheet extends StatelessWidget {
  final Policy policy;
  const PolicyDetailsSheet({super.key, required this.policy});
  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, PoliciesProvider>(
      builder: (context, themeProvider, policiesProvider, child) {
        final latestPolicy = policiesProvider.policies.firstWhere(
          (p) => p.policyNo == policy.policyNo,
          orElse: () => policy,
        );
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewPadding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getProductTypeColor(
                          themeProvider,
                          latestPolicy,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getProductTypeIcon(latestPolicy),
                        color: _getProductTypeColor(
                          themeProvider,
                          latestPolicy,
                        ),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                          context,
                        ),
                        children: [
                          Text(
                            latestPolicy.displayName,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            latestPolicy.policyNo ?? 'N/A',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(latestPolicy).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _getStatusColor(latestPolicy).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        _getStatusLabel(latestPolicy),
                        style: TextStyle(
                          color: _getStatusColor(latestPolicy),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                      context,
                    ),
                    children: [
                      _buildInfoRow(
                        context,
                        Icons.payments,
                        'Premium'.tr(),
                        '${latestPolicy.premium ?? 'N/A'} SAR',
                        themeProvider,
                      ),
                      if (latestPolicy.gross != null) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          context,
                          Icons.account_balance_wallet,
                          'Gross Amount'.tr(),
                          '${latestPolicy.gross} SAR',
                          themeProvider,
                        ),
                      ],
                      const SizedBox(height: 20),
                      _buildSectionHeader(
                        context,
                        'Coverage Period'.tr(),
                        Icons.calendar_today,
                        themeProvider,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        context,
                        Icons.event,
                        'From'.tr(),
                        latestPolicy.fromDate ?? 'N/A',
                        themeProvider,
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        context,
                        Icons.event_available,
                        'To'.tr(),
                        latestPolicy.toDate ?? 'N/A',
                        themeProvider,
                      ),
                      if (latestPolicy.policyIssueDate != null) ...[
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          context,
                          Icons.assignment,
                          'Issue Date'.tr(),
                          latestPolicy.policyIssueDate!,
                          themeProvider,
                        ),
                      ],
                      if (latestPolicy.productType == 'Motor') ...[
                        const SizedBox(height: 20),
                        _buildSectionHeader(
                          context,
                          'Vehicle Details'.tr(),
                          Icons.directions_car,
                          themeProvider,
                        ),
                        const SizedBox(height: 12),
                        if (latestPolicy.vehicleInfo.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.directions_car,
                            '${'Vehicle Make'.tr()} / ${'Vehicle Model'.tr()}',
                            latestPolicy.vehicleInfo,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (latestPolicy.plateNumber.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.confirmation_number,
                            'Plate Number'.tr(),
                            latestPolicy.plateNumber,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (latestPolicy.chassisNo != null &&
                            latestPolicy.chassisNo!.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.fingerprint,
                            'Chassis Number'.tr(),
                            latestPolicy.chassisNo!,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (latestPolicy.modelYear != null &&
                            latestPolicy.modelYear!.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.calendar_month,
                            'Model Year'.tr(),
                            latestPolicy.modelYear!,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (latestPolicy.najmStatus != null &&
                            latestPolicy.najmStatus!.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.info_outline,
                            'NAJAM STATUS',
                            latestPolicy.najmStatus!,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                      if (latestPolicy.productType == 'Medical') ...[
                        if (latestPolicy.chiStatus != null &&
                            latestPolicy.chiStatus!.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildSectionHeader(
                            context,
                            'CHI STATUS',
                            Icons.medical_information,
                            themeProvider,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            context,
                            Icons.info_outline,
                            'CHI STATUS',
                            latestPolicy.chiStatus!,
                            themeProvider,
                          ),
                        ],
                      ],
                      if (latestPolicy.endorsements != null &&
                          latestPolicy.endorsements!.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _buildSectionHeader(
                          context,
                          'Requests'.tr(),
                          Icons.edit_note,
                          themeProvider,
                        ),
                        const SizedBox(height: 12),
                        ...latestPolicy.endorsements!.map(
                          (endorsement) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  RtlHelper.getCrossAxisAlignment(context),
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _getEndorsementDisplayName(
                                          context,
                                          endorsement,
                                          latestPolicy.productType,
                                        ),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (endorsement.endorsementStatus != null)
                                      Container(
                                        margin: const EdgeInsets.only(left: 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getEndorsementStatusColor(
                                            endorsement.endorsementStatus,
                                          ).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          endorsement.endorsementStatus ??
                                              'N/A',
                                          style: TextStyle(
                                            color: _getEndorsementStatusColor(
                                              endorsement.endorsementStatus,
                                            ),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    if (endorsement.uwStatus != null)
                                      Container(
                                        margin: const EdgeInsets.only(left: 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getUwStatusColor(
                                            endorsement.uwStatus,
                                          ).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          'UW: ${endorsement.uwStatus}',
                                          style: TextStyle(
                                            color: _getUwStatusColor(
                                              endorsement.uwStatus,
                                            ),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (endorsement.endorsementno != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${'Endorsement Number'.tr()}: ${endorsement.endorsementno}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  children: [
                    if (latestPolicy.isActive) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              () => _showManagePolicyOptions(
                                context,
                                latestPolicy,
                              ),
                          icon: const Icon(Ionicons.create_outline),
                          label: Text('Manage Policy'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.primaryColor,
                            foregroundColor: AppColors.background,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        if (latestPolicy.policyURL != null &&
                            latestPolicy.policyURL!.isNotEmpty) ...[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  await UrlLauncherHelper.launchUrl(
                                    latestPolicy.policyURL!,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          'Opening policy document...',
                                        ),
                                        backgroundColor:
                                            themeProvider.primaryColor,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${'Error'.tr()}: Failed to open policy document',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.download),
                              label: Text('Download Policy'.tr()),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: themeProvider.primaryColor,
                                side: BorderSide(
                                  color: themeProvider.primaryColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close),
                            label: Text('Done'.tr()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeProvider.primaryColor,
                              foregroundColor: AppColors.background,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
    ThemeProvider themeProvider,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: themeProvider.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: themeProvider.primaryColor,
          ),
        ),
      ],
    );
  }
  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    ThemeProvider themeProvider,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Color _getProductTypeColor(ThemeProvider themeProvider, Policy policy) {
    switch (policy.productType?.toLowerCase()) {
      case 'motor':
        if (policy.policyType?.toLowerCase().contains('comprehensive') ==
            true) {
          return AppColors.productMotorComprehensive;
        } else if (policy.policyType?.toLowerCase().contains(
              'third party'.tr(),
            ) ==
            true) {
          return AppColors.productMotorThirdParty;
        } else if (policy.policyType?.toLowerCase().contains('leasing') ==
            true) {
          return AppColors.productMotorLeasing;
        }
        return AppColors.productMotor;
      case 'travel':
        return AppColors.productTravel;
      case 'medmal':
        return AppColors.productMedical;
      default:
        return themeProvider.primaryColor;
    }
  }
  IconData _getProductTypeIcon(Policy policy) {
    switch (policy.productType?.toLowerCase()) {
      case 'motor':
        return Icons.directions_car;
      case 'travel':
        return Icons.flight;
      case 'medmal':
        return Icons.medical_services;
      default:
        return Icons.description;
    }
  }
  Color _getStatusColor(Policy policy) {
    switch (policy.status?.toLowerCase()) {
      case 'active':
        return AppColors.statusActive;
      case 'expired':
        return AppColors.statusExpired;
      case 'cancelled':
        return AppColors.statusCancelled;
      default:
        return AppColors.statusExpired;
    }
  }
  String _getStatusLabel(Policy policy) {
    switch (policy.status?.toLowerCase()) {
      case 'active':
        return 'Active'.tr();
      case 'expired':
        return 'Expired'.tr();
      case 'cancelled':
        return 'Cancelled'.tr();
      default:
        return policy.status ?? 'Unknown'.tr();
    }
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
  bool _isFinalStatus(String status) {
    final statusLower = status.toLowerCase().trim();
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
    return finalStates.any(
      (finalState) =>
          statusLower == finalState || statusLower.contains(finalState),
    );
  }
  bool _hasPendingEndorsement(Policy policy) {
    if (policy.endorsements == null || policy.endorsements!.isEmpty) {
      return false;
    }
    for (final endorsement in policy.endorsements!) {
      final status = endorsement.endorsementStatus?.toLowerCase().trim();
      if (status != null && status.isNotEmpty) {
        final isPendingKeyword =
            status.contains('pending') || status.contains('pend');
        final isFinal = _isFinalStatus(status);
        if (isPendingKeyword && !isFinal) {
          return true;
        }
      }
      final uwStatus = endorsement.uwStatus?.toLowerCase().trim();
      if (uwStatus != null && uwStatus.isNotEmpty) {
        final isPendingKeyword =
            uwStatus.contains('pending') || uwStatus.contains('pend');
        final isFinal = _isFinalStatus(uwStatus);
        if (isPendingKeyword && !isFinal) {
          return true;
        }
      }
    }
    return false;
  }
  void _showManagePolicyOptions(BuildContext context, Policy policy) {
    Navigator.of(context).pop();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (context) => SafeArea(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20 + MediaQuery.of(context).viewPadding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    'Manage Policy'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (policy.productType != 'Medical') ...[
                            _buildManageOption(
                              context,
                              'Change General Info'.tr(),
                              'Update your contact and address details'.tr(),
                              Ionicons.person_circle_outline,
                              Colors.blue,
                              () {
                                Navigator.of(context).pop();
                                final route =
                                    policy.productType == 'Travel'
                                        ? '/endorsements/travel-change-general-info?policyNo=${policy.policyNo}'
                                        : '/endorsements/change-general-info?policyNo=${policy.policyNo}';
                                context.push(route);
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (policy.productType == 'Medical') ...[
                            _buildManageOption(
                              context,
                              'Member Addition'.tr(),
                              'Add new members to your policy'.tr(),
                              Ionicons.person_add_outline,
                              Colors.green,
                              () {
                                Navigator.of(context).pop();
                                if (_hasPendingEndorsement(policy)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Another endorsement is pending'.tr(),
                                      ),
                                      backgroundColor: AppColors.warning,
                                    ),
                                  );
                                  return;
                                }
                                context.push(
                                  '/endorsements/member-addition?policyNo=${policy.policyNo}&isNewFlow=true',
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildManageOption(
                              context,
                              'Member Deletion'.tr(),
                              'Remove members from your policy'.tr(),
                              Ionicons.person_remove_outline,
                              Colors.red,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/member-deletion?policyNo=${policy.policyNo}&isNewFlow=true',
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildManageOption(
                              context,
                              'Member Info Change'.tr(),
                              'Update member information'.tr(),
                              Ionicons.person_circle_outline,
                              Colors.orange,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/member-info-change?policyNo=${policy.policyNo}&isNewFlow=true',
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildManageOption(
                              context,
                              'Request'.tr(),
                              'View all requests'.tr(),
                              Ionicons.list_outline,
                              Colors.blue,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/medical-requests?policyNo=${policy.policyNo}',
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (policy.productType == 'Motor') ...[
                            _buildManageOption(
                              context,
                              'Motor Cancellation'.tr(),
                              'Cancel your motor policy and request refund'
                                  .tr(),
                              Ionicons.car_sport_outline,
                              Colors.orange,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/motor-cancellation?policyNo=${policy.policyNo}',
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildManageOption(
                              context,
                              'Update Sequence Number'.tr(),
                              'Change vehicle sequence number'.tr(),
                              Ionicons.keypad_outline,
                              Colors.purple,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/update-sequence?policyNo=${policy.policyNo}',
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildManageOption(
                              context,
                              'Driver Addition'.tr(),
                              'Add additional driver to your motor policy'.tr(),
                              Ionicons.person_add_outline,
                              Colors.green,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/driver-addition?policyNo=${policy.policyNo}',
                                );
                              },
                            ),
                          ],
                          if (policy.productType == 'Medmal') ...[
                            _buildManageOption(
                              context,
                              'Medmal Cancellation'.tr(),
                              'Cancel your medical malpractice policy'.tr(),
                              Ionicons.medical_outline,
                              AppColors.primary,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/medmal-cancellation?policyNo=${policy.policyNo}',
                                );
                              },
                            ),
                          ],
                          if (policy.productType == 'Travel') ...[
                            _buildManageOption(
                              context,
                              'Travel Cancellation'.tr(),
                              'Cancel your travel insurance policy'.tr(),
                              Ionicons.airplane_outline,
                              Colors.blue,
                              () {
                                Navigator.of(context).pop();
                                context.push(
                                  '/endorsements/travel-cancellation?policyNo=${policy.policyNo}',
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
    );
  }
  Widget _buildManageOption(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Ionicons.chevron_forward, color: color),
            ],
          ),
        ),
      ),
    );
  }
  String _getEndorsementDisplayName(
    BuildContext context,
    Endorsement endorsement,
    String? productType,
  ) {
    AppLogger.d('🔍 [POLICY_DETAILS] Getting display name for endorsement:');
    AppLogger.d('   - EndorsementType (raw): ${endorsement.endorsementType}');
    AppLogger.d('   - ProductType: $productType');
    final displayNameKey = endorsement.getDisplayNameKey(productType);
    AppLogger.d('   - DisplayNameKey: $displayNameKey');
    if (displayNameKey == null) {
      AppLogger.d('   - Using original API value: ${endorsement.endorsementType}');
      return endorsement.endorsementType ?? 'N/A';
    }
    String? localizedName;
    switch (displayNameKey) {
      case 'changeGeneralInfo':
        localizedName = 'Change General Info'.tr();
        break;
      case 'travelChangeGeneralInfo':
        localizedName = 'Travel Change in General Info'.tr();
        break;
      default:
        AppLogger.d(
          '   - Unknown displayNameKey: $displayNameKey, using original API value',
        );
        return endorsement.endorsementType ?? 'N/A';
    }
    AppLogger.d('   - Localized name: $localizedName');
    return localizedName;
  }
}