import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/travel_provider.dart';
import '../core/providers/theme_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../models/travel_ddl_response.dart';
import '../models/travel_member.dart';
import '../models/motor_ddl_response.dart';

class TravelPlanSelectionScreen extends StatefulWidget {
  const TravelPlanSelectionScreen({super.key});

  @override
  State<TravelPlanSelectionScreen> createState() =>
      _TravelPlanSelectionScreenState();
}

class _TravelPlanSelectionScreenState extends State<TravelPlanSelectionScreen> {
  String _calculateMemberType(TravelMember member) {
    if (member.childType != null && member.childType!.isNotEmpty) {
      return member.childType!;
    }

    if (member.dateOfBirth != null) {
      try {
        DateTime? dob;
        final dobStr = member.dateOfBirth!;
        
        if (dobStr.contains('/')) {
          final parts = dobStr.split('/');
          if (parts.length == 3) {
            final day = int.tryParse(parts[0]);
            final month = int.tryParse(parts[1]);
            final year = int.tryParse(parts[2]);
            if (day != null && month != null && year != null) {
              final gregorianYear = year + 579;
              dob = DateTime(gregorianYear, month, day);
            }
          }
        } else if (dobStr.contains('-')) {
          dob = DateTime.tryParse(dobStr);
        }

        if (dob != null) {
          final now = DateTime.now();
          var age = now.year - dob.year;
          if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
            age--;
          }
          
          if (age >= 76) return 'Senior2';
          if (age >= 71) return 'Senior1';
          if (age >= 16) return 'Adult';
          if (age >= 0) return 'Child';
        }
      } catch (e) {
        print('Error calculating member type: $e');
      }
    }

    return 'Adult';
  }

  Map<String, int> _getMemberCountsByType(TravelProvider travelProvider) {
    final counts = <String, int>{
      'Adult': 0,
      'Child': 0,
      'Senior1': 0,
      'Senior2': 0,
    };

    for (var member in travelProvider.members) {
      final type = _calculateMemberType(member);
      counts[type] = (counts[type] ?? 0) + 1;
    }

    return counts;
  }

  IconData _getMemberTypeIcon(String memberType) {
    switch (memberType) {
      case 'Child':
        return Icons.child_care;
      case 'Senior1':
      case 'Senior2':
        return Icons.elderly;
      default:
        return Icons.person;
    }
  }

  Color _getMemberTypeColor(String memberType) {
    switch (memberType) {
      case 'Child':
        return AppColors.success;
      case 'Senior1':
      case 'Senior2':
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  String _getMemberTypeLabel(String memberType) {
    switch (memberType) {
      case 'Child':
        return 'Child';
      case 'Senior1':
        return 'Senior 1';
      case 'Senior2':
        return 'Senior 2';
      default:
        return 'Adult';
    }
  }

  void _showPlanDetails(TravelPlanTypeItem plan, TravelProvider travelProvider, LanguageProvider languageProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Directionality(
            textDirection: languageProvider.textDirection,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Drag Handle
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textSecondary.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Close Button (Top Right)
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Plan Title
                          Text(
                            plan.planDescEn ?? plan.planDescAr ?? 'Plan ${plan.planCode}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Plan Code: ${plan.planCode}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ),
                          const SizedBox(height: 24),

                          // Plan Description
                          _buildDetailSection(
                            'Plan Description',
                            Icons.description,
                            plan.planDescEn ?? plan.planDescAr ?? 'No description available',
                          ),
                          const SizedBox(height: 16),

                          // Zone Information
                          if (plan.zoneCode != null) ...[
                            _buildDetailSection(
                              'Zone Coverage',
                              Icons.map,
                              _getZoneName(plan.zoneCode!, travelProvider),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Coverage Information
                          _buildCoverageDetailsSection(),
                          const SizedBox(height: 16),

                          // Member Compatibility
                          _buildMemberCompatibilitySection(travelProvider),
                          const SizedBox(height: 24),

                          // Selection Button
                          Consumer<TravelProvider>(
                            builder: (context, provider, child) {
                              final isSelected = provider.isPlanSelected(plan.planCode);
                              return SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    provider.togglePlanSelection(plan.planCode);
                                    if (mounted) {
                                      Navigator.of(context).pop();
                                    }
                                  },
                                  icon: Icon(isSelected ? Icons.check_circle : Icons.add_circle),
                                  label: Text(isSelected ? 'Deselect Plan' : 'Select Plan'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    backgroundColor: isSelected ? AppColors.error : AppColors.primary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailSection(String title, IconData icon, String content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildCoverageDetailsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.security, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Coverage Benefits',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildBenefitItem('Comprehensive medical coverage during travel'),
          _buildBenefitItem('Emergency medical evacuation'),
          _buildBenefitItem('Trip cancellation protection'),
          _buildBenefitItem('Baggage loss/damage coverage'),
          _buildBenefitItem('24/7 emergency assistance'),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String benefit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              benefit,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCompatibilitySection(TravelProvider travelProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.people, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Member Coverage',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'This plan will cover ${travelProvider.totalMembers} ${travelProvider.totalMembers == 1 ? 'member' : 'members'}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (travelProvider.members.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: travelProvider.members.map((member) {
                final type = _calculateMemberType(member);
                return Chip(
                  avatar: Icon(
                    _getMemberTypeIcon(type),
                    size: 18,
                    color: _getMemberTypeColor(type),
                  ),
                  label: Text(member.name ?? 'Member'),
                  backgroundColor: _getMemberTypeColor(type).withOpacity(0.1),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  String _getZoneName(String zoneCode, TravelProvider travelProvider) {
    final zone = travelProvider.zoneList
        .firstWhere(
          (z) => z.code == zoneCode,
          orElse: () => TravelZoneItem(code: '', descEn: '', descAr: ''),
        );
    return zone.descEn ?? zone.descAr ?? 'Zone $zoneCode';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, TravelProvider, ThemeProvider>(
      builder: (context, languageProvider, travelProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('Select Plan'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/travel-members',
                ),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                      children: [
                        // Member Summary Card
                        _buildMemberSummaryCard(travelProvider, themeProvider),
                        const SizedBox(height: 24),

                        // Travel Details Summary
                        _buildTravelDetailsCard(travelProvider, themeProvider),
                        const SizedBox(height: 24),

                        // Plans Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Available Plans',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            if (travelProvider.selectedPlanCodes.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${travelProvider.selectedPlanCodes.length} Selected',
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Plan Cards
                        if (travelProvider.travelPlanTypeList.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(48),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 48,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No plans available',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...travelProvider.travelPlanTypeList.map((plan) {
                            return _buildPlanCard(
                              plan,
                              travelProvider,
                              languageProvider,
                              themeProvider,
                            );
                          }),
                      ],
                    ),
                  ),
                ),
                // Navigation Buttons
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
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
                          onPressed: () => NavigationHelper.safePop(
                            context,
                            fallbackRoute: '/travel-members',
                          ),
                          child: const Text('Back'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: travelProvider.selectedPlanCodes.isNotEmpty
                              ? () {
                                  context.go('/travel-premium');
                                }
                              : null,
                          child: Text(
                            travelProvider.selectedPlanCodes.isNotEmpty
                                ? 'Next (${travelProvider.selectedPlanCodes.length} selected)'
                                : 'Select a Plan',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMemberSummaryCard(TravelProvider travelProvider, ThemeProvider themeProvider) {
    final memberCounts = _getMemberCountsByType(travelProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.people,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Travel Party',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${travelProvider.totalMembers} ${travelProvider.totalMembers == 1 ? 'Member' : 'Members'}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (memberCounts['Adult']! > 0)
                _buildMemberTypeBadge('Adult', memberCounts['Adult']!, Icons.person, AppColors.primary),
              if (memberCounts['Child']! > 0)
                _buildMemberTypeBadge('Child', memberCounts['Child']!, Icons.child_care, AppColors.success),
              if (memberCounts['Senior1']! > 0)
                _buildMemberTypeBadge('Senior 1', memberCounts['Senior1']!, Icons.elderly, AppColors.warning),
              if (memberCounts['Senior2']! > 0)
                _buildMemberTypeBadge('Senior 2', memberCounts['Senior2']!, Icons.elderly, AppColors.warning),
            ],
          ),
          if (travelProvider.members.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            ...travelProvider.members.take(3).map((member) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      _getMemberTypeIcon(_calculateMemberType(member)),
                      size: 18,
                      color: _getMemberTypeColor(_calculateMemberType(member)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        member.name ?? 'Member',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (travelProvider.members.length > 3)
              Text(
                'and ${travelProvider.members.length - 3} more...',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMemberTypeBadge(String label, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            '$label: $count',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTravelDetailsCard(TravelProvider travelProvider, ThemeProvider themeProvider) {
    final fromDate = travelProvider.travelFromDate;
    final toDate = travelProvider.travelToDate;
    final days = fromDate != null && toDate != null
        ? toDate.difference(fromDate).inDays + 1
        : 0;
    
    // Get destination name based on Travel To selection
    String? destinationName;
    if (travelProvider.selectedCountryToCode != null) {
      final destination = travelProvider.countriesList.firstWhere(
        (country) => country.countryCode == travelProvider.selectedCountryToCode,
        orElse: () => TravelCountryItem(countryCode: ''),
      );
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      destinationName = languageProvider.language == 'ar' 
          ? destination.countryNameAr 
          : destination.countryNameEn;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.flight_takeoff,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Travel Details',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$days ${days == 1 ? 'Day' : 'Days'}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (fromDate != null && toDate != null) ...[
            const SizedBox(height: 16),
            _buildTravelDetailRow(
              Icons.calendar_today,
              'From',
              '${fromDate.day}/${fromDate.month}/${fromDate.year}',
            ),
            const SizedBox(height: 8),
            _buildTravelDetailRow(
              Icons.calendar_today,
              'To',
              '${toDate.day}/${toDate.month}/${toDate.year}',
            ),
          ],
          if (destinationName != null && destinationName.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildTravelDetailRow(
              Icons.location_on,
              'Destination',
              destinationName!,
            ),
          ],
          if (days > 0) ...[
            const SizedBox(height: 8),
            _buildTravelDetailRow(
              Icons.access_time,
              'Travel Days',
              '$days ${days == 1 ? 'Day' : 'Days'}',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTravelDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(
    TravelPlanTypeItem plan,
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
    ThemeProvider themeProvider,
  ) {
    final isSelected = travelProvider.isPlanSelected(plan.planCode);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: isSelected ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          travelProvider.togglePlanSelection(plan.planCode);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.planDescEn ?? plan.planDescAr ?? 'Plan ${plan.planCode}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Plan Code: ${plan.planCode}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.1)
                          : AppColors.border.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      size: 28,
                    ),
                  ),
                ],
              ),
              if (plan.zoneCode != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.map, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        _getZoneName(plan.zoneCode!, travelProvider),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.people, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Covers ${travelProvider.totalMembers} ${travelProvider.totalMembers == 1 ? 'member' : 'members'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _showPlanDetails(plan, travelProvider, languageProvider);
                      },
                      icon: const Icon(Icons.info_outline),
                      label: const Text('View Details'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        travelProvider.togglePlanSelection(plan.planCode);
                      },
                      icon: Icon(isSelected ? Icons.check : Icons.add),
                      label: Text(isSelected ? 'Selected' : 'Select'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected ? AppColors.success : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
