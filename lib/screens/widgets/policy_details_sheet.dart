import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';
import '../../models/policy_model.dart';
import '../../l10n/app_localizations.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';

class PolicyDetailsSheet extends StatelessWidget {
  final Policy policy;

  const PolicyDetailsSheet({super.key, required this.policy});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getProductTypeColor(
                          themeProvider,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getProductTypeIcon(),
                        color: _getProductTypeColor(themeProvider),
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
                            policy.displayName,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            policy.policyNo ?? 'N/A',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _getStatusColor().withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        _getStatusLabel(),
                        style: TextStyle(
                          color: _getStatusColor(),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                      context,
                    ),
                    children: [
                      // Premium and Gross Amount
                      _buildInfoRow(
                        context,
                        Icons.payments,
                        AppLocalizations.of(context)!.premiumAmount,
                        '${policy.premium ?? 'N/A'} SAR',
                        themeProvider,
                      ),

                      if (policy.gross != null) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          context,
                          Icons.account_balance_wallet,
                          AppLocalizations.of(context)!.grossAmount,
                          '${policy.gross} SAR',
                          themeProvider,
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Coverage Period
                      _buildSectionHeader(
                        context,
                        AppLocalizations.of(context)!.coveragePeriod,
                        Icons.calendar_today,
                        themeProvider,
                      ),

                      const SizedBox(height: 12),

                      _buildInfoRow(
                        context,
                        Icons.event,
                        AppLocalizations.of(context)!.fromDate,
                        policy.fromDate ?? 'N/A',
                        themeProvider,
                      ),

                      const SizedBox(height: 8),

                      _buildInfoRow(
                        context,
                        Icons.event_available,
                        AppLocalizations.of(context)!.toDate,
                        policy.toDate ?? 'N/A',
                        themeProvider,
                      ),

                      if (policy.policyIssueDate != null) ...[
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          context,
                          Icons.assignment,
                          AppLocalizations.of(context)!.issueDate,
                          policy.policyIssueDate!,
                          themeProvider,
                        ),
                      ],

                      // Vehicle Details (for motor policies)
                      if (policy.productType == 'Motor') ...[
                        const SizedBox(height: 20),
                        _buildSectionHeader(
                          context,
                          AppLocalizations.of(context)!.vehicleDetails,
                          Icons.directions_car,
                          themeProvider,
                        ),

                        const SizedBox(height: 12),

                        if (policy.vehicleInfo.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.directions_car,
                            '${AppLocalizations.of(context)!.vehicleMake} / ${AppLocalizations.of(context)!.vehicleModel}',
                            policy.vehicleInfo,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],

                        if (policy.plateNumber.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.confirmation_number,
                            AppLocalizations.of(context)!.plateNumber,
                            policy.plateNumber,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],

                        if (policy.chassisNo != null &&
                            policy.chassisNo!.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.fingerprint,
                            AppLocalizations.of(context)!.chassisNumber,
                            policy.chassisNo!,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],

                        if (policy.modelYear != null &&
                            policy.modelYear!.isNotEmpty) ...[
                          _buildInfoRow(
                            context,
                            Icons.calendar_month,
                            AppLocalizations.of(context)!.modelYear,
                            policy.modelYear!,
                            themeProvider,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],

                      // Counts
                      const SizedBox(height: 20),
                      _buildSectionHeader(
                        context,
                        'Policy Information',
                        Icons.info,
                        themeProvider,
                      ),

                      const SizedBox(height: 12),

                      if (policy.driverCount != null &&
                          policy.driverCount! > 0) ...[
                        _buildInfoRow(
                          context,
                          Icons.person,
                          AppLocalizations.of(context)!.driversCount,
                          policy.driverCount.toString(),
                          themeProvider,
                        ),
                        const SizedBox(height: 8),
                      ],

                      if (policy.vehicleCount != null &&
                          policy.vehicleCount! > 0) ...[
                        _buildInfoRow(
                          context,
                          Icons.directions_car,
                          AppLocalizations.of(context)!.vehiclesCount,
                          policy.vehicleCount.toString(),
                          themeProvider,
                        ),
                        const SizedBox(height: 8),
                      ],

                      if (policy.membersCount != null &&
                          policy.membersCount! > 0) ...[
                        _buildInfoRow(
                          context,
                          Icons.people,
                          AppLocalizations.of(context)!.membersCount,
                          policy.membersCount.toString(),
                          themeProvider,
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Endorsements
                      if (policy.endorsements != null &&
                          policy.endorsements!.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _buildSectionHeader(
                          context,
                          AppLocalizations.of(context)!.endorsements,
                          Icons.edit_note,
                          themeProvider,
                        ),

                        const SizedBox(height: 12),

                        ...policy.endorsements!.map(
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
                                    Icon(
                                      Icons.edit,
                                      size: 16,
                                      color: themeProvider.primaryColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        endorsement.endorsementType ?? 'N/A',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getEndorsementStatusColor(
                                          endorsement.endorsementStatus,
                                        ).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        endorsement.endorsementStatus ?? 'N/A',
                                        style: TextStyle(
                                          color: _getEndorsementStatusColor(
                                            endorsement.endorsementStatus,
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
                                    '${AppLocalizations.of(context)!.endorsementNumber}: ${endorsement.endorsementno}',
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

              // Action buttons
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  children: [
                    // Manage Policy button
                    if (policy.isActive) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showManagePolicyOptions(
                            context,
                            policy,
                          ),
                          icon: const Icon(Ionicons.create_outline),
                          label: Text(
                            AppLocalizations.of(context)!.managePolicy,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.primaryColor,
                            foregroundColor: AppColors.background,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    // Download and Done buttons
                    Row(
                      children: [
                        if (policy.policyURL != null &&
                            policy.policyURL!.isNotEmpty) ...[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Opening policy document...'),
                                    backgroundColor: themeProvider.primaryColor,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.download),
                              label: Text(
                                AppLocalizations.of(context)!.downloadPolicy,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: themeProvider.primaryColor,
                                side: BorderSide(color: themeProvider.primaryColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close),
                            label: Text(AppLocalizations.of(context)!.done),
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

  Color _getProductTypeColor(ThemeProvider themeProvider) {
    switch (policy.productType?.toLowerCase()) {
      case 'motor':
        if (policy.policyType?.toLowerCase().contains('comprehensive') ==
            true) {
          return AppColors.productMotorComprehensive;
        } else if (policy.policyType?.toLowerCase().contains('third party') ==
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

  IconData _getProductTypeIcon() {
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

  Color _getStatusColor() {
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

  String _getStatusLabel() {
    switch (policy.status?.toLowerCase()) {
      case 'active':
        return 'Active';
      case 'expired':
        return 'Expired';
      case 'cancelled':
        return 'Cancelled';
      default:
        return policy.status ?? 'Unknown';
    }
  }

  Color _getEndorsementStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return AppColors.statusActive;
      case 'pending':
        return AppColors.warning;
      case 'closed':
        return AppColors.statusExpired;
      default:
        return AppColors.statusExpired;
    }
  }

  void _showManagePolicyOptions(BuildContext context, Policy policy) {
    Navigator.of(context).pop(); // Close the policy details sheet first
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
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
              AppLocalizations.of(context)!.managePolicy,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildManageOption(
              context,
              AppLocalizations.of(context)!.changeGeneralInfo,
              AppLocalizations.of(context)!.changeGeneralInfoDesc,
              Ionicons.person_circle_outline,
              Colors.blue,
              () {
                Navigator.of(context).pop();
                context.push('/endorsements/change-general-info');
              },
            ),
            const SizedBox(height: 12),
            if (policy.productType == 'Motor') ...[
              _buildManageOption(
                context,
                AppLocalizations.of(context)!.motorCancellation,
                AppLocalizations.of(context)!.motorCancellationDesc,
                Ionicons.car_sport_outline,
                Colors.orange,
                () {
                  Navigator.of(context).pop();
                  context.push('/endorsements/motor-cancellation');
                },
              ),
              const SizedBox(height: 12),
              _buildManageOption(
                context,
                AppLocalizations.of(context)!.updateSequence,
                AppLocalizations.of(context)!.updateSequenceDesc,
                Ionicons.keypad_outline,
                Colors.purple,
                () {
                  Navigator.of(context).pop();
                  context.push('/endorsements/update-sequence');
                },
              ),
            ],
            if (policy.productType == 'Medmal') ...[
              _buildManageOption(
                context,
                AppLocalizations.of(context)!.medmalCancellation,
                AppLocalizations.of(context)!.medmalCancellationDesc,
                Ionicons.medical_outline,
                Colors.red,
                () {
                  Navigator.of(context).pop();
                  context.push('/endorsements/medmal-cancellation');
                },
              ),
              const SizedBox(height: 12),
              _buildManageOption(
                context,
                AppLocalizations.of(context)!.changeHospitalProfession,
                AppLocalizations.of(context)!.changeHospitalProfessionDesc,
                Ionicons.business_outline,
                Colors.teal,
                () {
                  Navigator.of(context).pop();
                  context.push('/endorsements/change-hospital-profession');
                },
              ),
            ],
            const SizedBox(height: 20),
          ],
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
}








