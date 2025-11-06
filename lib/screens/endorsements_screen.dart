import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/policies_provider.dart';
import '../core/providers/endorsements_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../config/theme.dart';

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
          // Header with gradient background
          SliverToBoxAdapter(
            child: _buildHeader(context, themeProvider),
          ),
          
          // Content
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
                            AppLocalizations.of(context)!.endorsementsTitle,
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
                            AppLocalizations.of(context)!.endorsementsSubtitle,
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

  Widget _buildContent(
    BuildContext context,
    ThemeProvider themeProvider,
    PoliciesProvider policiesProvider,
    EndorsementsProvider endorsementsProvider,
  ) {
    final policies = policiesProvider.policies;
    
    if (policies.isEmpty) {
      return _buildEmptyState(context, themeProvider);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Endorsements',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildEndorsementCards(context, themeProvider),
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

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          Text(
            'Available Endorsements',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ..._buildEndorsementCardsList(context, themeProvider),
        ]),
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
              AppLocalizations.of(context)!.noPoliciesForEndorsement,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.noPoliciesMessageEndorsement,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/motor-registration'),
              icon: const Icon(Ionicons.add_circle_outline),
              label: const Text('Get Started'),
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

  Widget _buildEndorsementCards(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return Column(
      children: [
        _buildEndorsementCard(
          context,
          themeProvider,
          AppLocalizations.of(context)!.changeGeneralInfo,
          AppLocalizations.of(context)!.changeGeneralInfoDesc,
          Ionicons.person_circle_outline,
          Colors.blue,
          () => context.push('/endorsements/change-general-info'),
        ),
        const SizedBox(height: 12),
        _buildEndorsementCard(
          context,
          themeProvider,
          AppLocalizations.of(context)!.motorCancellation,
          AppLocalizations.of(context)!.motorCancellationDesc,
          Ionicons.car_sport_outline,
          Colors.orange,
          () => context.push('/endorsements/motor-cancellation'),
        ),
        const SizedBox(height: 12),
        _buildEndorsementCard(
          context,
          themeProvider,
          AppLocalizations.of(context)!.medmalCancellation,
          AppLocalizations.of(context)!.medmalCancellationDesc,
          Ionicons.medical_outline,
          Colors.red,
          () => context.push('/endorsements/medmal-cancellation'),
        ),
        const SizedBox(height: 12),
        _buildEndorsementCard(
          context,
          themeProvider,
          AppLocalizations.of(context)!.updateSequence,
          AppLocalizations.of(context)!.updateSequenceDesc,
          Ionicons.keypad_outline,
          Colors.purple,
          () => context.push('/endorsements/update-sequence'),
        ),
        const SizedBox(height: 12),
        _buildEndorsementCard(
          context,
          themeProvider,
          AppLocalizations.of(context)!.changeHospitalProfession,
          AppLocalizations.of(context)!.changeHospitalProfessionDesc,
          Ionicons.business_outline,
          Colors.teal,
          () => context.push('/endorsements/change-hospital-profession'),
        ),
      ],
    );
  }

  List<Widget> _buildEndorsementCardsList(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return [
      _buildEndorsementCard(
        context,
        themeProvider,
        AppLocalizations.of(context)!.changeGeneralInfo,
        AppLocalizations.of(context)!.changeGeneralInfoDesc,
        Ionicons.person_circle_outline,
        Colors.blue,
        () => context.push('/endorsements/change-general-info'),
      ),
      const SizedBox(height: 12),
      _buildEndorsementCard(
        context,
        themeProvider,
        AppLocalizations.of(context)!.motorCancellation,
        AppLocalizations.of(context)!.motorCancellationDesc,
        Ionicons.car_sport_outline,
        Colors.orange,
        () => context.push('/endorsements/motor-cancellation'),
      ),
      const SizedBox(height: 12),
      _buildEndorsementCard(
        context,
        themeProvider,
        AppLocalizations.of(context)!.medmalCancellation,
        AppLocalizations.of(context)!.medmalCancellationDesc,
        Ionicons.medical_outline,
        Colors.red,
        () => context.push('/endorsements/medmal-cancellation'),
      ),
      const SizedBox(height: 12),
      _buildEndorsementCard(
        context,
        themeProvider,
        AppLocalizations.of(context)!.updateSequence,
        AppLocalizations.of(context)!.updateSequenceDesc,
        Ionicons.keypad_outline,
        Colors.purple,
        () => context.push('/endorsements/update-sequence'),
      ),
      const SizedBox(height: 12),
      _buildEndorsementCard(
        context,
        themeProvider,
        AppLocalizations.of(context)!.changeHospitalProfession,
        AppLocalizations.of(context)!.changeHospitalProfessionDesc,
        Ionicons.business_outline,
        Colors.teal,
        () => context.push('/endorsements/change-hospital-profession'),
      ),
    ];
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

