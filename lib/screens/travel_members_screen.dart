import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/services/travel_service.dart';
import '../models/travel_insured_info_request.dart';
import '../models/travel_insured_info_response.dart';
import '../models/travel_member.dart';
import '../models/motor_ddl_response.dart';
import 'widgets/custom_dropdown.dart';
import 'widgets/hijri_date_picker.dart';

class TravelMembersScreen extends StatefulWidget {
  const TravelMembersScreen({super.key});

  @override
  State<TravelMembersScreen> createState() => _TravelMembersScreenState();
}

class _TravelMembersScreenState extends State<TravelMembersScreen> {
  bool _isLoadingMembers = false;
  final Set<int> _loadingMemberIndexes = {}; // Track which members are being loaded

  @override
  void initState() {
    super.initState();
    _loadExistingMembers();
  }

  Future<void> _loadExistingMembers() async {
    setState(() {
      _isLoadingMembers = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final travelProvider = Provider.of<TravelProvider>(context, listen: false);

      // Auto-populate main user if members list is empty
      if (travelProvider.members.isEmpty) {
        await _createMainUserMember(authProvider, travelProvider);
      }

      // Note: We skip calling GetInsuredInfoTravel API here because it requires doBHijri
      // The API will be properly called from the Insured Info screen when user enters DOB
    } catch (e) {
      print('Could not load existing members: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMembers = false;
        });
      }
    }
  }

  Future<void> _createMainUserMember(
    AuthProvider authProvider,
    TravelProvider travelProvider,
  ) async {
    try {
      final iqamaNo = authProvider.iqamaNo;
      final regNo = authProvider.regNo;
      final insuredName = authProvider.insuredName;

      // Must have at least IQAMA to create member
      if (iqamaNo == null || iqamaNo.isEmpty) {
        print('⚠️ [TRAVEL_MEMBERS] Cannot create main user member: IQAMA missing');
        return;
      }

      print('🔍 [TRAVEL_MEMBERS] Creating main user member...');

      // Note: We skip calling GetInsuredInfoTravel API here because it requires doBHijri
      // The API will be called properly from the Insured Info screen when user enters DOB
      // For now, we create a basic member with available data from AuthProvider
      TravelInsuredInfoResponse? insuredInfo;

      // Extract user information (prefer API response, fallback to AuthProvider)
      final userInfo = insuredInfo?.insuredInfo;
      final name = userInfo?.nameEng ?? userInfo?.nameAr ?? insuredName ?? 'User';
      final birthDateH = userInfo?.birthDateH;
      final birthDateG = userInfo?.birthDateG;
      final genderCode = userInfo?.genderCode;
      final nationalityCode = userInfo?.nationalityCode;
      final insuredIdNo = userInfo?.insuredIdNo ?? iqamaNo;
      
      // Log to verify data is being extracted
      print('🔍 [TRAVEL_MEMBERS] Extracted user info:');
      print('   Name: $name');
      print('   BirthDateH: $birthDateH');
      print('   BirthDateG: $birthDateG');
      print('   GenderCode: $genderCode');
      print('   NationalityCode: $nationalityCode');
      print('   InsuredIdNo: $insuredIdNo');

      // Find "Self" relation code from relation list (typically code "1")
      int? relationCode;
      if (travelProvider.relationList.isNotEmpty) {
        final selfRelation = travelProvider.relationList.firstWhere(
          (r) {
            final descEnLower = r.descEn?.toLowerCase() ?? '';
            return descEnLower.contains('self') ||
                descEnLower.contains('primary') ||
                r.code == '1';
          },
          orElse: () => DropdownItem(code: '', desc: ''),
        );
        if (selfRelation.code.isNotEmpty) {
          relationCode = int.tryParse(selfRelation.code);
        }
      }

      // Calculate member type from DOB
      String? childType;
      if (birthDateH != null && birthDateH.isNotEmpty) {
        childType = _calculateMemberTypeFromDOB(birthDateH);
      } else if (birthDateG != null && birthDateG.isNotEmpty) {
        try {
          final dob = DateTime.tryParse(birthDateG);
          if (dob != null) {
            final now = DateTime.now();
            final age = now.year - dob.year;
            final adjustedAge = (now.month < dob.month || 
                (now.month == dob.month && now.day < dob.day)) 
                ? age - 1 : age;
            
            if (adjustedAge >= 76) {
              childType = 'Senior2';
            } else if (adjustedAge >= 71) {
              childType = 'Senior1';
            } else if (adjustedAge >= 16) {
              childType = 'Adult';
            } else {
              childType = 'Child';
            }
          }
        } catch (e) {
          print('⚠️ [TRAVEL_MEMBERS] Error calculating age from DOB: $e');
        }
      }

      // Create TravelMember object
      final mainUserMember = TravelMember(
        iqamaNumber: iqamaNo,
        idNumber: insuredIdNo,
        name: name,
        dateOfBirth: birthDateH,
        dateOfBirthG: birthDateG,
        genderCode: genderCode,
        nationalityCode: nationalityCode,
        relationCode: relationCode,
        childType: childType ?? 'Adult', // Default to Adult if can't calculate
      );

      // Add member if it doesn't already exist
      travelProvider.addMemberIfNotExists(mainUserMember);
      print('✅ [TRAVEL_MEMBERS] Main user member created and added');
    } catch (e) {
      print('❌ [TRAVEL_MEMBERS] Error creating main user member: $e');
    }
  }

  String _calculateMemberTypeFromDOB(String hijriDOB) {
    try {
      DateTime? dob;
      if (hijriDOB.contains('/')) {
        final parts = hijriDOB.split('/');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day != null && month != null && year != null) {
            // Approximate conversion: Hijri year + 579 = Gregorian year
            final gregorianYear = year + 579;
            dob = DateTime(gregorianYear, month, day);
          }
        }
      } else if (hijriDOB.contains('-')) {
        dob = DateTime.tryParse(hijriDOB);
      }

      if (dob != null) {
        final now = DateTime.now();
        final age = now.year - dob.year;
        final adjustedAge = (now.month < dob.month || 
            (now.month == dob.month && now.day < dob.day)) 
            ? age - 1 : age;
        
        if (adjustedAge >= 76) {
          return 'Senior2';
        } else if (adjustedAge >= 71) {
          return 'Senior1';
        } else if (adjustedAge >= 16) {
          return 'Adult';
        } else {
          return 'Child';
        }
      }
    } catch (e) {
      print('⚠️ [TRAVEL_MEMBERS] Error calculating member type from DOB: $e');
    }
    return 'Adult'; // Default
  }

  void _getPlans() {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    if (travelProvider.totalMembers >= 1) {
      if (mounted) {
        context.go('/travel-plan-selection');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one member'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _calculateMemberType(TravelMember member, TravelProvider travelProvider) {
    // Try to use childType if available
    if (member.childType != null && member.childType!.isNotEmpty) {
      return member.childType!;
    }

    // Calculate from DOB if available
    if (member.dateOfBirth != null) {
      try {
        // Parse Hijri date (format: DD/MM/YYYY or YYYY-MM-DD)
        DateTime? dob;
        final dobStr = member.dateOfBirth!;
        
        if (dobStr.contains('/')) {
          final parts = dobStr.split('/');
          if (parts.length == 3) {
            final day = int.tryParse(parts[0]);
            final month = int.tryParse(parts[1]);
            final year = int.tryParse(parts[2]);
            if (day != null && month != null && year != null) {
              // Convert Hijri to Gregorian (approximate: Hijri + 579 years)
              final gregorianYear = year + 579;
              dob = DateTime(gregorianYear, month, day);
            }
          }
        } else if (dobStr.contains('-')) {
          dob = DateTime.tryParse(dobStr);
        }

        if (dob != null) {
          final now = DateTime.now();
          final age = now.year - dob.year;
          if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
            // Subtract 1 if birthday hasn't occurred this year
            final adjustedAge = age - 1;
            
            if (adjustedAge >= 76) {
              return 'Senior2'; // 76-79
            } else if (adjustedAge >= 71) {
              return 'Senior1'; // 71-75
            } else if (adjustedAge >= 16) {
              return 'Adult'; // 16-70
            } else if (adjustedAge >= 0) {
              return 'Child'; // 3 months - 16 years (assuming minimum age is met)
            }
          } else {
            if (age >= 76) {
              return 'Senior2';
            } else if (age >= 71) {
              return 'Senior1';
            } else if (age >= 16) {
              return 'Adult';
            } else if (age >= 0) {
              return 'Child';
            }
          }
        }
      } catch (e) {
        print('Error calculating member type: $e');
      }
    }

    return 'Adult'; // Default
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

  String _getGenderName(int? genderCode, TravelProvider travelProvider) {
    if (genderCode == null) return 'Not Available';
    final gender = travelProvider.genderList
        .firstWhere(
          (g) => g.code == genderCode.toString(),
          orElse: () => DropdownItem(code: '', desc: ''),
        );
    return gender.descEn ?? gender.descAr ?? gender.desc ?? 'Not Available';
  }

  String _getNationalityName(int? nationalityCode, TravelProvider travelProvider) {
    if (nationalityCode == null) return 'Not Available';
    final nationality = travelProvider.nationalityList
        .firstWhere(
          (n) => n.code == nationalityCode.toString(),
          orElse: () => DropdownItem(code: '', desc: ''),
        );
    return nationality.descEn ?? nationality.descAr ?? nationality.desc ?? 'Not Available';
  }

  String _getRelationName(int? relationCode, TravelProvider travelProvider) {
    if (relationCode == null) return 'Not Available';
    final relation = travelProvider.relationList
        .firstWhere(
          (r) => r.code == relationCode.toString(),
          orElse: () => DropdownItem(code: '', desc: ''),
        );
    return relation.descEn ?? relation.descAr ?? relation.desc ?? 'Not Available';
  }

  String _formatDate(String? dateStr, {bool isHijri = true}) {
    if (dateStr == null || dateStr.isEmpty) return 'Not Available';
    
    try {
      // Handle different date formats
      if (dateStr.contains('-')) {
        // Format: YYYY-MM-DD or YYYY-MM-DD HH:mm:ss
        final parts = dateStr.split(' ')[0].split('-');
        if (parts.length == 3) {
          if (isHijri) {
            // Hijri: YYYY-MM-DD -> DD/MM/YYYY
            return '${parts[2]}/${parts[1]}/${parts[0]}';
          } else {
            // Gregorian: YYYY-MM-DD -> DD/MM/YYYY
            return '${parts[2]}/${parts[1]}/${parts[0]}';
          }
        }
      } else if (dateStr.contains('/')) {
        // Already formatted, return as is
        return dateStr.split(' ')[0]; // Remove time if present
      }
      return dateStr;
    } catch (e) {
      print('⚠️ [TRAVEL_MEMBERS] Error formatting date: $e');
      return dateStr;
    }
  }

  Future<void> _fetchMemberDetails(String iqamaNo, int memberIndex) async {
    if (!mounted) return;
    
    setState(() {
      _loadingMemberIndexes.add(memberIndex);
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final travelProvider = Provider.of<TravelProvider>(context, listen: false);
      final regNo = authProvider.regNo;

      if (regNo == null || iqamaNo.isEmpty) {
        print('⚠️ [TRAVEL_MEMBERS] Cannot fetch member details: Missing RegNo or IQAMA');
        return;
      }

      print('🔍 [TRAVEL_MEMBERS] Fetching details for member: $iqamaNo');

      // Fetch insured info for this member
      final request = TravelInsuredInfoRequest(
        iqamaNo: iqamaNo,
        doBHijri: '',
        regNo: int.parse(regNo),
      );

      final response = await TravelService.getTravelInsuredInfo(request: request);
      
      if (response.success && response.data != null) {
        final insuredInfo = response.data!;
        final userInfo = insuredInfo.insuredInfo;
        final dependents = insuredInfo.dependents ?? [];

        // Get current member first
        final currentMember = travelProvider.members[memberIndex];
        
        // Check if this member is a dependent by matching name
        TravelDependentInfo? dependentInfo;
        for (var dep in dependents) {
          // Try to match by name (first name or full name)
          if (dep.dependentNameEn != null && dep.dependentNameEn!.isNotEmpty &&
              currentMember.name != null && currentMember.name!.isNotEmpty) {
            final depFirstName = dep.dependentNameEn!.split(' ').first.toLowerCase();
            final memberFirstName = currentMember.name!.split(' ').first.toLowerCase();
            final matches = depFirstName == memberFirstName || 
                           dep.dependentNameEn!.toLowerCase().contains(memberFirstName);
            
            if (matches) {
              dependentInfo = dep;
              break;
            }
          }
        }

        // Update member with complete details
        // Use dependent info if found, otherwise use userInfo (for main user)
        final updatedMember = TravelMember(
          iqamaNumber: currentMember.iqamaNumber ?? iqamaNo,
          idNumber: dependentInfo?.dependentNameEn != null 
              ? null // Dependents might not have InsuredIdNo
              : (userInfo?.insuredIdNo ?? currentMember.idNumber),
          name: dependentInfo?.dependentNameEn ?? 
                userInfo?.nameEng ?? 
                userInfo?.nameAr ?? 
                currentMember.name,
          dateOfBirth: dependentInfo?.dependentBirthDate ?? 
                      userInfo?.birthDateH ?? 
                      currentMember.dateOfBirth,
          dateOfBirthG: dependentInfo?.dependentBirthDateG ?? 
                       userInfo?.birthDateG ?? 
                       currentMember.dateOfBirthG,
          genderCode: dependentInfo?.dependentGenderCode ?? 
                     userInfo?.genderCode ?? 
                     currentMember.genderCode,
          nationalityCode: dependentInfo?.dependentNationalityCode ?? 
                          userInfo?.nationalityCode ?? 
                          currentMember.nationalityCode,
          relationCode: dependentInfo?.dependentRelationCode ?? 
                       currentMember.relationCode,
          passportType: currentMember.passportType,
          passportNumber: dependentInfo?.dependentPassportNo ?? 
                          currentMember.passportNumber,
          passportExpDate: dependentInfo?.dependentPassportExpDateG ?? 
                          currentMember.passportExpDate,
          childType: currentMember.childType,
          idImageUrl: currentMember.idImageUrl,
          passportImageUrl: currentMember.passportImageUrl,
          winterCover: currentMember.winterCover,
        );

        // Update the member in provider
        travelProvider.updateMember(memberIndex, updatedMember);
        print('✅ [TRAVEL_MEMBERS] Member details updated successfully');
      } else {
        print('⚠️ [TRAVEL_MEMBERS] Failed to fetch member details: ${response.message}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to fetch member details: ${response.message ?? "Unknown error"}'),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [TRAVEL_MEMBERS] Error fetching member details: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading member details: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingMemberIndexes.remove(memberIndex);
        });
      }
    }
  }

  bool _isMemberDataComplete(TravelMember member) {
    return member.dateOfBirth != null &&
        member.dateOfBirth!.isNotEmpty &&
        member.genderCode != null &&
        member.nationalityCode != null;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, TravelProvider>(
      builder: (context, languageProvider, travelProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('Family Members'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/travel',
                ),
              ),
            ),
            body: _isLoadingMembers
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                            children: [
                              // Member Summary Header
                              Container(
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
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Total Members',
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                    color: AppColors.textSecondary,
                                                  ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${travelProvider.totalMembers}',
                                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.people,
                                            size: 32,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Members List
                              if (travelProvider.members.isEmpty)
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
                                        Icons.people_outline,
                                        size: 64,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No members added yet',
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Add family members to include them in your travel insurance',
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ...travelProvider.members.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final member = entry.value;
                                  final memberType = _calculateMemberType(member, travelProvider);
                                  return _buildMemberCard(
                                    context,
                                    member,
                                    index,
                                    memberType,
                                    travelProvider,
                                    languageProvider,
                                  );
                                }),

                              const SizedBox(height: 16),

                              // Add Member Button
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    _showAddMemberDialog(context, travelProvider, languageProvider);
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Member'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Navigation Button
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border(top: BorderSide(color: AppColors.border)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => NavigationHelper.safePop(
                                  context,
                                  fallbackRoute: '/travel',
                                ),
                                child: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _getPlans,
                                child: const Text('Get Plans'),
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

  Widget _buildMemberCard(
    BuildContext context,
    TravelMember member,
    int index,
    String memberType,
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    final memberTypeColor = _getMemberTypeColor(memberType);
    final memberTypeIcon = _getMemberTypeIcon(memberType);
    final memberTypeLabel = _getMemberTypeLabel(memberType);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: memberTypeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            memberTypeIcon,
            color: memberTypeColor,
            size: 24,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              member.name ?? 'Member ${index + 1}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: memberTypeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    memberTypeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: memberTypeColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'IQAMA: ${member.iqamaNumber ?? "N/A"}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.error),
              onPressed: () {
                travelProvider.removeMember(index);
              },
            ),
          ],
        ),
        onExpansionChanged: (isExpanded) async {
          // Fetch member details when expanded if data is incomplete
          if (isExpanded && !_isMemberDataComplete(member) && member.iqamaNumber != null) {
            await _fetchMemberDetails(member.iqamaNumber!, index);
          }
        },
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _loadingMemberIndexes.contains(index)
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMemberDetailRow(
                        Icons.badge,
                        'IQAMA Number',
                        member.iqamaNumber ?? 'Not Available',
                      ),
                const SizedBox(height: 12),
                _buildMemberDetailRow(
                  Icons.calendar_today,
                  'Date of Birth (Hijri)',
                  _formatDate(member.dateOfBirth, isHijri: true),
                ),
                if (member.dateOfBirthG != null && member.dateOfBirthG!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildMemberDetailRow(
                    Icons.calendar_today_outlined,
                    'Date of Birth (Gregorian)',
                    _formatDate(member.dateOfBirthG, isHijri: false),
                  ),
                ],
                const SizedBox(height: 12),
                _buildMemberDetailRow(
                  Icons.person_outline,
                  'Gender',
                  _getGenderName(member.genderCode, travelProvider),
                ),
                const SizedBox(height: 12),
                _buildMemberDetailRow(
                  Icons.public,
                  'Nationality',
                  _getNationalityName(member.nationalityCode, travelProvider),
                ),
                const SizedBox(height: 12),
                _buildMemberDetailRow(
                  Icons.family_restroom,
                  'Relation',
                  _getRelationName(member.relationCode, travelProvider),
                ),
                if (member.passportNumber != null && member.passportNumber!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildMemberDetailRow(
                    Icons.book,
                    'Passport Number',
                    member.passportNumber!,
                  ),
                ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddMemberDialog(
    BuildContext context,
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    // Check if dropdowns are loaded
    if (travelProvider.genderList.isEmpty &&
        travelProvider.nationalityList.isEmpty &&
        travelProvider.relationList.isEmpty &&
        travelProvider.passportTypesList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dropdown data is loading. Please wait...'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 2),
        ),
      );
      
      // Try to reload dropdowns
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.regNo != null && authProvider.iqamaNo != null) {
        travelProvider.loadDropdownData(
          regNo: authProvider.regNo!,
          insuredIdNo: authProvider.iqamaNo!,
        );
      }
      return;
    }

    showDialog(
      context: context,
      builder: (context) => _AddMemberDialog(
        travelProvider: travelProvider,
        languageProvider: languageProvider,
        onSave: (member) {
          travelProvider.addMember(member);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Member added successfully'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
      ),
    );
  }
}

class _AddMemberDialog extends StatefulWidget {
  final TravelProvider travelProvider;
  final LanguageProvider languageProvider;
  final Function(TravelMember) onSave;

  const _AddMemberDialog({
    required this.travelProvider,
    required this.languageProvider,
    required this.onSave,
  });

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _iqamaController = TextEditingController();
  final _nameController = TextEditingController();
  final _passportNumberController = TextEditingController();
  String? _selectedHijriDate;
  String? _selectedGenderCode;
  String? _selectedNationalityCode;
  String? _selectedRelationCode;
  String? _selectedPassportType;
  bool _selectedWinterCover = false;
  bool _isFetchingDetails = false;

  @override
  void dispose() {
    _iqamaController.dispose();
    _nameController.dispose();
    _passportNumberController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetails() async {
    final iqamaNo = _iqamaController.text.trim();
    final doBHijri = _selectedHijriDate;

    if (iqamaNo.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter IQAMA number'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    if (doBHijri == null || doBHijri.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select date of birth'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    setState(() {
      _isFetchingDetails = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final regNo = authProvider.regNo;

      if (regNo == null) {
        throw Exception('Registration number not available');
      }

      final request = TravelInsuredInfoRequest(
        iqamaNo: iqamaNo,
        doBHijri: doBHijri,
        regNo: int.parse(regNo),
      );

      final response = await TravelService.getTravelInsuredInfo(request: request);

      if (mounted) {
        if (response.success && response.data != null && response.data!.insuredInfo != null) {
          final userInfo = response.data!.insuredInfo!;
          
          setState(() {
            // Prefill name from API
            if (userInfo.nameEng != null && userInfo.nameEng!.isNotEmpty) {
              _nameController.text = userInfo.nameEng!;
            }
            
            // Prefill gender
            if (userInfo.genderCode != null) {
              _selectedGenderCode = userInfo.genderCode.toString();
            }
            
            // Prefill nationality
            if (userInfo.nationalityCode != null) {
              _selectedNationalityCode = userInfo.nationalityCode.toString();
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Details fetched successfully'),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? 'Failed to fetch details'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [TRAVEL_MEMBERS] Error fetching details: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingDetails = false;
        });
      }
    }
  }

  List<DropdownMenuItem<String>> _getUniqueDropdownItems(
    List<DropdownItem> items,
    String language,
  ) {
    // Use a Map to track seen codes and keep only the first occurrence
    final seenCodes = <String, bool>{};
    final uniqueItems = <DropdownMenuItem<String>>[];

    if (items.isEmpty) {
      print('⚠️ [TRAVEL_MEMBERS] Dropdown items list is empty');
      return uniqueItems;
    }

    int duplicateCount = 0;
    for (var item in items) {
      // Skip items with null or empty codes
      if (item.code.isEmpty) {
        print('⚠️ [TRAVEL_MEMBERS] Skipping item with empty code');
        continue;
      }

      // Only add if we haven't seen this code before
      if (!seenCodes.containsKey(item.code)) {
        seenCodes[item.code] = true;
        final displayText = language == 'ar'
            ? (item.descAr ?? item.descEn ?? item.desc ?? item.code)
            : (item.descEn ?? item.descAr ?? item.desc ?? item.code);
        
        if (displayText.isEmpty || displayText == item.code) {
          print('⚠️ [TRAVEL_MEMBERS] Item missing description text for code: ${item.code}');
        }

        uniqueItems.add(
          DropdownMenuItem<String>(
            value: item.code,
            child: Text(displayText),
          ),
        );
      } else {
        duplicateCount++;
      }
    }

    if (duplicateCount > 0) {
      print('⚠️ [TRAVEL_MEMBERS] Found $duplicateCount duplicate dropdown items');
    }

    print('✅ [TRAVEL_MEMBERS] Created ${uniqueItems.length} unique dropdown items from ${items.length} total items');
    return uniqueItems;
  }

  void _saveMember() {
    if (_formKey.currentState!.validate()) {
      if (_selectedHijriDate == null || _selectedHijriDate!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select date of birth'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final member = TravelMember(
        iqamaNumber: _iqamaController.text.trim(),
        idNumber: _iqamaController.text.trim(),
        name: _nameController.text.trim(),
        dateOfBirth: _selectedHijriDate,
        genderCode: _selectedGenderCode != null ? int.tryParse(_selectedGenderCode!) : null,
        nationalityCode: _selectedNationalityCode != null ? int.tryParse(_selectedNationalityCode!) : null,
        relationCode: _selectedRelationCode != null ? int.tryParse(_selectedRelationCode!) : null,
        passportType: _selectedPassportType,
        passportNumber: _passportNumberController.text.trim().isNotEmpty
            ? _passportNumberController.text.trim()
            : null,
        winterCover: _selectedWinterCover,
      );

      widget.onSave(member);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.languageProvider.textDirection,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Family Member',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _iqamaController,
                        decoration: const InputDecoration(
                          labelText: 'IQAMA Number *',
                          hintText: 'Enter IQAMA number',
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'IQAMA number is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          hintText: 'Enter full name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      HijriDatePicker(
                        initialValue: _selectedHijriDate,
                        label: 'Date of Birth (Hijri)',
                        hint: 'Select date of birth',
                        onChanged: (value) {
                          setState(() {
                            _selectedHijriDate = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Date of birth is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _isFetchingDetails ? null : _fetchDetails,
                        icon: _isFetchingDetails
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.download),
                        label: Text(_isFetchingDetails ? 'Fetching...' : 'Fetch Details'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Builder(
                        builder: (context) {
                          final uniqueItems = _getUniqueDropdownItems(
                            widget.travelProvider.genderList,
                            widget.languageProvider.language,
                          );
                          // Ensure selected value exists in items
                          final validValue = _selectedGenderCode != null &&
                                  uniqueItems.any((item) => item.value == _selectedGenderCode)
                              ? _selectedGenderCode
                              : null;

                          return DropdownButtonFormField<String>(
                            value: validValue,
                            decoration: const InputDecoration(
                              labelText: 'Gender',
                              hintText: 'Select gender',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                            ),
                            items: uniqueItems,
                            onChanged: (value) {
                              setState(() {
                                _selectedGenderCode = value;
                              });
                            },
                            validator: (value) {
                              return null;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Builder(
                        builder: (context) {
                          final uniqueItems = _getUniqueDropdownItems(
                            widget.travelProvider.nationalityList,
                            widget.languageProvider.language,
                          );
                          final validValue = _selectedNationalityCode != null &&
                                  uniqueItems.any((item) => item.value == _selectedNationalityCode)
                              ? _selectedNationalityCode
                              : null;

                          return DropdownButtonFormField<String>(
                            value: validValue,
                            decoration: const InputDecoration(
                              labelText: 'Nationality',
                              hintText: 'Select nationality',
                              prefixIcon: Icon(Icons.public),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                            ),
                            items: uniqueItems,
                            onChanged: (value) {
                              setState(() {
                                _selectedNationalityCode = value;
                              });
                            },
                            validator: (value) {
                              return null;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Builder(
                        builder: (context) {
                          final uniqueItems = _getUniqueDropdownItems(
                            widget.travelProvider.relationList,
                            widget.languageProvider.language,
                          );
                          final validValue = _selectedRelationCode != null &&
                                  uniqueItems.any((item) => item.value == _selectedRelationCode)
                              ? _selectedRelationCode
                              : null;

                          return DropdownButtonFormField<String>(
                            value: validValue,
                            decoration: const InputDecoration(
                              labelText: 'Relation',
                              hintText: 'Select relation',
                              prefixIcon: Icon(Icons.family_restroom),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                            ),
                            items: uniqueItems,
                            onChanged: (value) {
                              setState(() {
                                _selectedRelationCode = value;
                              });
                            },
                            validator: (value) {
                              return null;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Builder(
                        builder: (context) {
                          final uniqueItems = _getUniqueDropdownItems(
                            widget.travelProvider.passportTypesList,
                            widget.languageProvider.language,
                          );
                          final validValue = _selectedPassportType != null &&
                                  uniqueItems.any((item) => item.value == _selectedPassportType)
                              ? _selectedPassportType
                              : null;

                          return DropdownButtonFormField<String>(
                            value: validValue,
                            decoration: const InputDecoration(
                              labelText: 'Passport Type (Optional)',
                              hintText: 'Select passport type',
                              prefixIcon: Icon(Icons.book),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                              ),
                            ),
                            items: uniqueItems,
                            onChanged: (value) {
                              setState(() {
                                _selectedPassportType = value;
                              });
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passportNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Passport Number (Optional)',
                          hintText: 'Enter passport number',
                          prefixIcon: Icon(Icons.book),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CheckboxListTile(
                        title: const Text('Winter Cover'),
                        value: _selectedWinterCover,
                        onChanged: (value) {
                          setState(() {
                            _selectedWinterCover = value ?? false;
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              // Actions
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _saveMember,
                      child: const Text('Add Member'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
