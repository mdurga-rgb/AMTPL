import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/policies_provider.dart';
import '../core/providers/endorsements_provider.dart';
import '../core/services/medical_service.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../config/theme.dart';
import 'widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
class _EndorsementCardData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String route;
  final bool isAction;
  _EndorsementCardData({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.route,
    required this.isAction,
  });
}
class EndorsementsScreen extends StatefulWidget {
  const EndorsementsScreen({super.key});
  @override
  State<EndorsementsScreen> createState() => _EndorsementsScreenState();
}
class _EndorsementsScreenState extends State<EndorsementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPolicies();
    });
  }
  Future<void> _loadPolicies() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final policiesProvider = Provider.of<PoliciesProvider>(context, listen: false);
    final endorsementsProvider = Provider.of<EndorsementsProvider>(context, listen: false);
    if (authProvider.currentUser?.identityNo != null) {
      final identityNo = authProvider.currentUser!.identityNo!;
      await policiesProvider.fetchPolicies(identityNo);
      endorsementsProvider.setPolicies(policiesProvider.policies);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer5<LanguageProvider, AuthProvider, ThemeProvider,
        PoliciesProvider, EndorsementsProvider>(
      builder: (context, languageProvider, authProvider, themeProvider,
          policiesProvider, endorsementsProvider, child) {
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
                onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/dashboard'),
              ),
            ),
            body: SafeArea(
              child: _buildScrollableContent(
                context,
                themeProvider,
                policiesProvider,
                endorsementsProvider,
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildScrollableContent(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
    EndorsementsProvider endorsementsProvider,
  ) {
    return RefreshIndicator(
      onRefresh: () => _loadPolicies(),
      color: themeProvider.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(context, themeProvider),
          ),
          _buildSliverContent(
            context,
            themeProvider,
            policiesProvider,
            endorsementsProvider,
          ),
        ],
      ),
    );
  }
  Widget _buildHeader(BuildContext context, ThemeProvider themeProvider) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeProvider.primaryColor,
            themeProvider.primaryColor.withOpacity(0.7),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Ionicons.create,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                        children: [
                          Text(
                            'Policy Endorsements'.tr(),
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage and update your insurance policies'.tr(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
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
  }
  Widget _buildSliverContent(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
    EndorsementsProvider endorsementsProvider,
  ) {
    final policies = policiesProvider.policies;
    if (policies.isEmpty) {
      return SliverFillRemaining(
        child: _buildEmptyState(context, themeProvider),
      );
    }
    final endorsementCards = [
      _EndorsementCardData(
        title: 'Change General Info'.tr(),
        description: 'Update your contact and address details'.tr(),
        icon: Ionicons.person_circle_outline,
        color: Colors.blue,
        route: '/endorsements/change-general-info',
        isAction: false,
      ),
      _EndorsementCardData(
        title: 'Motor Cancellation'.tr(),
        description: 'Cancel your motor policy and request refund'.tr(),
        icon: Ionicons.car_sport_outline,
        color: Colors.orange,
        route: '/endorsements/motor-cancellation',
        isAction: false,
      ),
      _EndorsementCardData(
        title: 'Medmal Cancellation'.tr(),
        description: 'Cancel your medical malpractice policy'.tr(),
        icon: Ionicons.medical_outline,
        color: AppColors.primary,
        route: '/endorsements/medmal-cancellation',
        isAction: false,
      ),
      _EndorsementCardData(
        title: 'Update Sequence Number'.tr(),
        description: 'Change vehicle sequence number'.tr(),
        icon: Ionicons.keypad_outline,
        color: Colors.purple,
        route: '/endorsements/update-sequence',
        isAction: false,
      ),
      _EndorsementCardData(
        title: 'Travel Change in General Info',
        description: 'Update your travel policy general information',
        icon: Ionicons.person_circle_outline,
        color: Colors.blue,
        route: '/endorsements/travel-change-general-info',
        isAction: false,
      ),
      _EndorsementCardData(
        title: 'Travel Cancellation',
        description: 'Cancel your travel insurance policy',
        icon: Ionicons.airplane_outline,
        color: Colors.blue,
        route: '/endorsements/travel-cancellation',
        isAction: false,
      ),
      _EndorsementCardData(
        title: 'Member Info Change',
        description: 'Update member information for medical policy',
        icon: Ionicons.person_outline,
        color: AppColors.primary,
        route: '',
        isAction: true,
      ),
    ];
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index == 0) {
              return Text(
                'Policy Endorsements'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              );
            }
            if (index == 1) {
              return const SizedBox(height: 16);
            }
            final itemIndex = index - 2;
            if (itemIndex.isEven) {
              final cardIndex = itemIndex ~/ 2;
              if (cardIndex < endorsementCards.length) {
                final cardData = endorsementCards[cardIndex];
                if (cardData.isAction) {
                  return _buildEndorsementCard(
                    context,
                    themeProvider,
                    cardData.title,
                    cardData.description,
                    cardData.icon,
                    cardData.color,
                    () => _handleMemberInfoChange(context, themeProvider),
                  );
                } else {
                  return _buildEndorsementCard(
                    context,
                    themeProvider,
                    cardData.title,
                    cardData.description,
                    cardData.icon,
                    cardData.color,
                    () => context.push(cardData.route),
                  );
                }
              }
            } else {
              return const SizedBox(height: 12);
            }
            return const SizedBox.shrink();
          },
          childCount: 2 + (endorsementCards.length * 2) - 1,
        ),
      ),
    );
  }
  Widget _buildEmptyState(BuildContext context, ThemeProvider themeProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Ionicons.document_outline,
              size: 80,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No eligible policies found'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'You need at least one active policy to create an endorsement'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/motor-registration'),
              icon: const Icon(Ionicons.add_circle_outline),
              label: Text('Get Started'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _handleMemberInfoChange(
    BuildContext context,
    ThemeProvider themeProvider,
  ) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final endorsementsProvider = Provider.of<EndorsementsProvider>(context, listen: false);
    final medmalPolicies = endorsementsProvider.getMedmalPolicies();
    if (medmalPolicies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No medical policies found'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final selectedPolicy = medmalPolicies.first;
    final policyNo = selectedPolicy.policyNo ?? '';
    final regNo = authProvider.regNo ?? '';
    if (policyNo.isEmpty || regNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Policy number or registration number is missing'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
    try {
      final policyNoInt = int.tryParse(policyNo) ?? 0;
      if (policyNoInt == 0) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Invalid policy number'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      if (endorsementsProvider.hasPendingEndorsement(selectedPolicy)) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Another endorsement is pending for this policy'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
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
        if (context.mounted) {
          Navigator.pop(context);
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
        }
        return;
      }
      final endorsementNo = addEndorsementResponse.data!.endorsementNo;
      if (endorsementNo == null || endorsementNo.isEmpty) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Endorsement number is missing'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      if (context.mounted) {
        Navigator.pop(context);
        context.push(
          '/endorsements/member-info-change?regNo=$regNo&policyNo=$policyNo&endorsementNo=$endorsementNo',
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  Widget _buildEndorsementCard(
    BuildContext context,
    ThemeProvider themeProvider,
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
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.2),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 32,
                ),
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
              Icon(
                Ionicons.chevron_forward,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}