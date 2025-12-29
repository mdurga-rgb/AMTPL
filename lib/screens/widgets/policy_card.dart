import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../models/policy_model.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/motor_insurance_provider.dart';
import '../../core/utils/rtl_helper.dart';
import '../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
class PolicyCard extends StatelessWidget {
  final Policy policy;
  final VoidCallback? onTap;
  const PolicyCard({super.key, required this.policy, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getProductTypeColor(
                                themeProvider,
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _getProductTypeColor(
                                  themeProvider,
                                ).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getProductTypeIcon(),
                                  size: 14,
                                  color: _getProductTypeColor(themeProvider),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _getProductTypeLabel(),
                                    style: TextStyle(
                                      color: _getProductTypeColor(
                                        themeProvider,
                                      ),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor().withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusColor().withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            _getStatusLabel(),
                            style: TextStyle(
                              color: _getStatusColor(),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                              context,
                            ),
                            children: [
                              Text(
                                'Policy Number'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                policy.policyNo ?? 'N/A',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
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
                                'Policy Type'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                policy.displayName,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: RtlHelper.getTextAlign(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (policy.productType == 'Motor' &&
                        policy.vehicleInfo.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Ionicons.car,
                              size: 20,
                              color: themeProvider.primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    RtlHelper.getCrossAxisAlignment(context),
                                children: [
                                  Text(
                                    policy.vehicleInfo,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (policy.plateNumber.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${'Plate Number'.tr()}: ${policy.plateNumber}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                              context,
                            ),
                            children: [
                              Text(
                                'Coverage Period'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${policy.fromDate ?? 'N/A'} - ${policy.toDate ?? 'N/A'}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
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
                                'Premium'.tr(),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                policy.premium != null
                                    ? '${double.tryParse(policy.premium!)?.toStringAsFixed(2) ?? policy.premium} SAR'
                                    : 'N/A',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: themeProvider.primaryColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (policy.endorsements != null &&
                        policy.endorsements!.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: themeProvider.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${policy.endorsements!.length} ${'Requests'.tr()}',
                          style: TextStyle(
                            color: themeProvider.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    if (policy.productType == 'Medical' &&
                        policy.sponsorId != null &&
                        policy.sponsorId!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.productMedical.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Ionicons.person,
                              size: 14,
                              color: AppColors.productMedical,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${'Sponsor No'.tr()}: ${policy.sponsorId}',
                              style: TextStyle(
                                color: AppColors.productMedical,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (policy.productType == 'Motor' &&
                        policy.isRenewal == true &&
                        policy.vehSequenceNo != null &&
                        policy.vehSequenceNo!.isNotEmpty &&
                        policy.policyNo != null &&
                        policy.policyNo!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final motorProvider =
                                Provider.of<MotorInsuranceProvider>(
                                  context,
                                  listen: false,
                                );
                            motorProvider.clear();
                            motorProvider.startRenewalFlow(
                              policy.policyNo!,
                              policy.vehSequenceNo!,
                            );
                            context.go('/motor-registration');
                          },
                          icon: const Icon(Ionicons.refresh, size: 18),
                          label: Text('Renew Policy'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.primaryColor,
                            foregroundColor: AppColors.background,
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
          ),
        );
      },
    );
  }
  Color _getProductTypeColor(ThemeProvider themeProvider) {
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
      case 'domestichelper':
      case 'domestic helper':
        return AppColors.productDomesticHelper;
      default:
        return themeProvider.primaryColor;
    }
  }
  IconData _getProductTypeIcon() {
    switch (policy.productType?.toLowerCase()) {
      case 'motor':
        return Ionicons.car;
      case 'travel':
        return Ionicons.airplane;
      case 'medmal':
        return Ionicons.medical;
      case 'domestichelper':
      case 'domestic helper':
        return Ionicons.person;
      default:
        return Ionicons.document;
    }
  }
  String _getProductTypeLabel() {
    switch (policy.productType?.toLowerCase()) {
      case 'motor':
        return 'Motor'.tr();
      case 'travel':
        return 'Travel'.tr();
      case 'medmal':
        return 'Medmal'.tr();
      case 'medical':
        return 'Medical'.tr();
      case 'domestichelper':
      case 'domestic helper':
        return 'Domestic Helper'.tr();
      default:
        return policy.productType ?? 'Policy'.tr();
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
        return 'Active'.tr();
      case 'expired':
        return 'Expired'.tr();
      case 'cancelled':
        return 'Cancelled'.tr();
      default:
        return policy.status ?? 'Unknown'.tr();
    }
  }
}