import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/services/storage_service.dart';
import '../widgets/language_toggle_button.dart';
import 'widgets/travel_bottom_sheet_dropdown.dart';
import 'widgets/back_confirmation_dialog.dart';
import '../models/motor_ddl_response.dart';
import '../models/travel_ddl_response.dart';
import '../core/utils/age_validator.dart';
import '../core/utils/date_input_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class TravelFormScreen extends StatefulWidget {
  const TravelFormScreen({super.key});
  @override
  State<TravelFormScreen> createState() => _TravelFormScreenState();
}
class _TravelFormScreenState extends State<TravelFormScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _memberCountersKey = GlobalKey();
  bool _isInitialized = false;
  bool _hasReturnedFromNavigation = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final travelProvider = Provider.of<TravelProvider>(
        context,
        listen: false,
      );
      AppLogger.d('🔍 [TRAVEL_FORM] initState: Checking navigation context');
      if (mounted) {
        setState(() {});
      }
      final hasSavedQuotation =
          travelProvider.quotationNumber != null &&
          travelProvider.quotationNumber!.isNotEmpty;
      if (hasSavedQuotation) {
        AppLogger.d('✅ [TRAVEL_FORM] Has saved quotation, preserving state');
        _loadData();
        return;
      }
      if (!_hasExistingFormData(travelProvider)) {
        AppLogger.d('🆕 [TRAVEL_FORM] Fresh start detected, clearing all data');
        travelProvider.clear();
        if (mounted) {
          setState(() {
            _isInitialized = false;
          });
        }
        _loadDropdownDataOnly();
        return;
      }
      AppLogger.d(
        '↩️ [TRAVEL_FORM] Back navigation detected, preserving state',
      );
      if ((travelProvider.travelFromDate != null ||
              travelProvider.travelToDate != null) &&
          !travelProvider.showAddMembers) {
        travelProvider.setShowAddMembers(true);
        AppLogger.d(
          '✅ [TRAVEL_FORM] Auto-enabled Add Members section (dates exist)',
        );
      }
      if (travelProvider.totalMembersCount > 0 &&
          !travelProvider.showAddMembers) {
        travelProvider.setShowAddMembers(true);
        AppLogger.d(
          '✅ [TRAVEL_FORM] Auto-enabled Add Members section (members exist)',
        );
      }
      travelProvider.restoreMemberState();
      _loadData();
    });
  }
  bool _hasExistingFormData(TravelProvider provider) {
    return provider.travelFromDate != null ||
        provider.travelToDate != null ||
        provider.totalMembersCount > 0 ||
        provider.selectedToCountryCode != null ||
        provider.selectedTripTypeCode != null ||
        provider.members.isNotEmpty ||
        provider.premiumData != null ||
        provider.proposalNo != null;
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    AppLogger.d('🔄 [TRAVEL_FORM] didChangeDependencies: Checking state');
    AppLogger.d(
      '   📅 Current provider dates: from=${travelProvider.travelFromDate?.toString().substring(0, 10) ?? "null"}, to=${travelProvider.travelToDate?.toString().substring(0, 10) ?? "null"}',
    );
    AppLogger.d('   👥 Members count: ${travelProvider.totalMembersCount}');
    AppLogger.d('   🎯 showAddMembers: ${travelProvider.showAddMembers}');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _hasReturnedFromNavigation = false;
        });
      }
    });
  }
  @override
  void didUpdateWidget(TravelFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _hasReturnedFromNavigation = true;
    AppLogger.d(
      '🔄 [TRAVEL_FORM] didUpdateWidget: Widget updated, marking for refresh',
    );
  }
  void _loadData() {
    if (!mounted || _isInitialized) return;
    _isInitialized = true;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    if (regNo != null && iqamaNo != null) {
      if (!travelProvider.isDataLoaded) {
        travelProvider
            .loadDropdownData(regNo: regNo, insuredIdNo: iqamaNo)
            .catchError((error) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Failed to load travel options. Please try again.',
                    ),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            });
      }
    }
  }
  void _loadDropdownDataOnly() {
    if (!mounted || _isInitialized) return;
    _isInitialized = true;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    if (regNo != null && iqamaNo != null) {
      if (!travelProvider.isDataLoaded) {
        travelProvider
            .loadDropdownData(regNo: regNo, insuredIdNo: iqamaNo)
            .catchError((error) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Failed to load travel options. Please try again.',
                    ),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            });
      }
    }
  }
  Future<void> _onContinue() async {
    AppLogger.d('🔍 [TRAVEL_FORM] _onContinue: Starting...');
    if (!_formKey.currentState!.validate()) {
      AppLogger.d('❌ [TRAVEL_FORM] _onContinue: Form validation failed');
      return;
    }
    AppLogger.d('✅ [TRAVEL_FORM] _onContinue: Form validation passed');
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    if (travelProvider.selectedToCountryCode == null ||
        travelProvider.selectedToCountryCode!.isEmpty) {
      AppLogger.d('❌ [TRAVEL_FORM] _onContinue: To Country not selected');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select To Country'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    AppLogger.d('✅ [TRAVEL_FORM] _onContinue: To Country validation passed');
    AppLogger.d('✅ [TRAVEL_FORM] _onContinue: To Country validation passed');
    if (travelProvider.totalMembersCount < 1) {
      AppLogger.d(
        '❌ [TRAVEL_FORM] _onContinue: No members selected (totalMembersCount: ${travelProvider.totalMembersCount})',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Atleast one member is required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    AppLogger.d(
      '✅ [TRAVEL_FORM] _onContinue: Member count validation passed (totalMembersCount: ${travelProvider.totalMembersCount})',
    );
    if (travelProvider.showAddMembers && travelProvider.totalMembersCount > 0) {
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: Validating member categories...',
      );
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: showAddMembers: ${travelProvider.showAddMembers}, totalMembersCount: ${travelProvider.totalMembersCount}',
      );
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: Counters - Child: ${travelProvider.childCount}, Adult: ${travelProvider.adultCount}, Senior: ${travelProvider.seniorCount}',
      );
      final validationError = travelProvider.validateMemberCategories();
      if (validationError != null) {
        AppLogger.d(
          '❌ [TRAVEL_FORM] _onContinue: Member category validation failed: $validationError',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.language == 'ar'
                  ? validationError.tr()
                  : validationError,
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
        if (mounted) {
          setState(() {});
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _scrollToMemberCounters();
          }
        });
        return;
      }
      AppLogger.d(
        '✅ [TRAVEL_FORM] _onContinue: Member category validation passed',
      );
    }
    if (!travelProvider.isTravelFormValid) {
      AppLogger.d(
        '❌ [TRAVEL_FORM] _onContinue: Travel form validation failed (isTravelFormValid: false)',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill all required fields'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    AppLogger.d('✅ [TRAVEL_FORM] _onContinue: Travel form validation passed');
    final travelFromDate = travelProvider.travelFromDate;
    final travelToDate = travelProvider.travelToDate;
    final now = DateTime.now();
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    if (travelFromDate != null) {
      final normalizedTravelFromDate = DateTime(
        travelFromDate.year,
        travelFromDate.month,
        travelFromDate.day,
      );
      if (normalizedTravelFromDate.isBefore(tomorrow)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Travel from date must be from tomorrow onwards'.tr(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    if (regNo == null || iqamaNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'User information not available. Please log in again'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!travelProvider.isInsuredInfoLoaded &&
        travelProvider.proposalNo == null &&
        !travelProvider.hasActiveQuotation) {
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: Fetching insured info (not loaded)...',
      );
      if (!mounted) {
        AppLogger.d(
          '⚠️ [TRAVEL_FORM] _onContinue: Widget not mounted, returning',
        );
        return;
      }
      final isSaudiId = iqamaNo.isNotEmpty && iqamaNo[0] == '1';
      final isIqama = iqamaNo.isNotEmpty && iqamaNo[0] == '2';
      if (isSaudiId) {
        final dobHijri = StorageService.getDobHijri();
        if (dobHijri == null || dobHijri.isEmpty) {
          AppLogger.d(
            '❌ [TRAVEL_FORM] _onContinue: DOB Hijri not available for Saudi ID',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Date of birth not available. Please log in again'.tr(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        AppLogger.d(
          '🔍 [TRAVEL_FORM] _onContinue: Saudi ID detected, using Hijri DOB from storage',
        );
      } else if (isIqama) {
        AppLogger.d(
          '🔍 [TRAVEL_FORM] _onContinue: Iqama detected, DOB will be extracted from IQAMA number',
        );
      }
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: Calling fetchTravelInsuredInfo...',
      );
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: Parameters - regNo: $regNo, iqamaNo: $iqamaNo',
      );
      final insuredInfoSuccess = await travelProvider.fetchTravelInsuredInfo(
        regNo: regNo,
        insuredIdNo: iqamaNo,
        manageLoading: true,
      );
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: fetchTravelInsuredInfo result: $insuredInfoSuccess',
      );
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: hasActiveQuotation: ${travelProvider.hasActiveQuotation}',
      );
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: premiumErrorMessage: ${travelProvider.premiumErrorMessage}',
      );
      AppLogger.d(
        '🔍 [TRAVEL_FORM] _onContinue: errorMessage: ${travelProvider.errorMessage}',
      );
      if (!insuredInfoSuccess && !travelProvider.hasActiveQuotation) {
        AppLogger.d(
          '❌ [TRAVEL_FORM] _onContinue: Insured info fetch failed and no active quotation',
        );
        final errorMsg =
            travelProvider.premiumErrorMessage ??
            travelProvider.errorMessage ??
            'Failed to fetch insured information. Please check your connection and try again.';
        AppLogger.d('❌ [TRAVEL_FORM] _onContinue: Error message: $errorMsg');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
        }
        return;
      }
      AppLogger.d(
        '✅ [TRAVEL_FORM] _onContinue: Insured info loaded successfully',
      );
    } else {
      AppLogger.d(
        '✅ [TRAVEL_FORM] _onContinue: Insured info already loaded (isInsuredInfoLoaded: ${travelProvider.isInsuredInfoLoaded}, proposalNo: ${travelProvider.proposalNo}, hasActiveQuotation: ${travelProvider.hasActiveQuotation})',
      );
    }
    if (!mounted) {
      AppLogger.d(
        '⚠️ [TRAVEL_FORM] _onContinue: Widget not mounted before fetchTravelPremium, returning',
      );
      return;
    }
    AppLogger.d('🔍 [TRAVEL_FORM] _onContinue: Calling fetchTravelPremium...');
    AppLogger.d(
      '🔍 [TRAVEL_FORM] _onContinue: Parameters - regNo: $regNo, insuredIdNo: $iqamaNo, proposalNo: ${travelProvider.proposalNo}',
    );
    AppLogger.d(
      '🔍 [TRAVEL_FORM] _onContinue: Member counts - Child: ${travelProvider.childCount}, Adult: ${travelProvider.adultCount}, Senior: ${travelProvider.seniorCount}',
    );
    final success = await travelProvider.fetchTravelPremium(
      regNo: regNo,
      insuredIdNo: iqamaNo,
      proposalNo: null,
    );
    AppLogger.d(
      '🔍 [TRAVEL_FORM] _onContinue: fetchTravelPremium result: $success',
    );
    AppLogger.d(
      '🔍 [TRAVEL_FORM] _onContinue: premiumErrorMessage: ${travelProvider.premiumErrorMessage}',
    );
    AppLogger.d(
      '🔍 [TRAVEL_FORM] _onContinue: premiumData: ${travelProvider.premiumData != null ? "exists" : "null"}',
    );
    if (!mounted) {
      AppLogger.d(
        '⚠️ [TRAVEL_FORM] _onContinue: Widget not mounted after fetchTravelPremium, returning',
      );
      return;
    }
    if (success) {
      AppLogger.d(
        '✅ [TRAVEL_FORM] _onContinue: Premium fetch successful, navigating to /travel-premium',
      );
      try {
        context.go('/travel-premium');
        AppLogger.d(
          '✅ [TRAVEL_FORM] _onContinue: Navigation to /travel-premium completed',
        );
      } catch (e) {
        AppLogger.d('❌ [TRAVEL_FORM] _onContinue: Navigation error: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'Navigation failed'.tr()}: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } else {
      AppLogger.d('❌ [TRAVEL_FORM] _onContinue: Premium fetch failed');
      final errorMsg =
          travelProvider.premiumErrorMessage ??
          'Failed to fetch premium information. Please try again'.tr();
      AppLogger.d(
        '❌ [TRAVEL_FORM] _onContinue: Displaying error message: $errorMsg',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, TravelProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        travelProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (!didPop) {
                final shouldExit = await BackConfirmationDialog.show(context);
                if (!shouldExit) return;
                travelProvider.clear();
                context.go('/dashboard');
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () async {
                    final shouldExit = await BackConfirmationDialog.show(
                      context,
                    );
                    if (!shouldExit) return;
                    travelProvider.clear();
                    context.go('/dashboard');
                  },
                ),
                actions: [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child:
                    travelProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : travelProvider.errorMessage != null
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
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Text(
                                  travelProvider.errorMessage!,
                                  style: const TextStyle(
                                    color: AppColors.error,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _loadData,
                                child: Text('Retry'.tr()),
                              ),
                            ],
                          ),
                        )
                        : _buildFormContent(
                          context,
                          travelProvider,
                          languageProvider,
                        ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildFormContent(
    BuildContext context,
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    if (travelProvider.premiumErrorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          travelProvider.clearErrorMessage();
        }
      });
    }
    final hasActiveQuotationBanner =
        travelProvider.hasActiveQuotation &&
        travelProvider.activeQuotationNumber != null;
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                children: [
                  _buildSectionHeader(
                    context,
                    'Travel Insurance'.tr(),
                    Icons.flight_takeoff,
                  ),
                  if (hasActiveQuotationBanner) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'You have an active quotation (${travelProvider.activeQuotationNumber}). You can continue to create a new one.'
                                  .tr(),
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Consumer<TravelProvider>(
                    builder: (context, provider, child) {
                      return _buildFromCountryField(
                        context,
                        provider,
                        languageProvider,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Consumer<TravelProvider>(
                    builder: (context, provider, child) {
                      return FormField<String>(
                        key: ValueKey(
                          'to_country_field_${provider.selectedToCountryCode}',
                        ),
                        initialValue: provider.selectedToCountryCode,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Select To Country'.tr();
                          }
                          return null;
                        },
                        builder: (FormFieldState<String> field) {
                          if (field.value != provider.selectedToCountryCode) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (field.mounted &&
                                  field.value !=
                                      provider.selectedToCountryCode) {
                                field.didChange(provider.selectedToCountryCode);
                              }
                            });
                          }
                          return _buildToCountryDropdown(
                            context,
                            provider,
                            languageProvider,
                            field: field,
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Consumer<TravelProvider>(
                    builder: (context, provider, child) {
                      return _buildDatePicker(
                        context,
                        key: ValueKey(
                          'from_date_${provider.travelFromDate?.toString() ?? 'null'}',
                        ),
                        label: 'Travel From Date'.tr(),
                        selectedDate: provider.travelFromDate,
                        onDateSelected: (date) {
                          provider.setTravelFromDate(date);
                          if (mounted) {
                            setState(() {});
                          }
                        },
                        firstDate: DateTime.now().add(const Duration(days: 1)),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 2),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Consumer<TravelProvider>(
                    builder: (context, provider, child) {
                      return _buildDatePicker(
                        context,
                        key: ValueKey(
                          'to_date_${provider.travelToDate?.toString() ?? 'null'}',
                        ),
                        label: 'Travel To Date'.tr(),
                        selectedDate: provider.travelToDate,
                        onDateSelected: (date) {
                          provider.setTravelToDate(date);
                          if (mounted) {
                            setState(() {});
                          }
                        },
                        firstDate:
                            provider.travelFromDate != null
                                ? provider.travelFromDate!.add(
                                  const Duration(days: 1),
                                )
                                : DateTime.now().add(const Duration(days: 2)),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 2),
                        ),
                      );
                    },
                  ),
                  if (travelProvider.travelFromDate != null &&
                      travelProvider.travelToDate != null) ...[
                    const SizedBox(height: 16),
                    Builder(
                      builder: (context) {
                        final travelDays =
                            travelProvider.travelToDate!
                                .difference(travelProvider.travelFromDate!)
                                .inDays +
                            1;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Travel Days: $travelDays',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 24),
                  _buildMemberCountersSection(context, travelProvider),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        () => NavigationHelper.safePop(
                          context,
                          fallbackRoute: '/dashboard',
                        ),
                    child: Text('Back'.tr()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        (travelProvider.isTravelFormValid &&
                                !travelProvider.isLoadingPremium &&
                                !travelProvider.isLoadingInsuredInfo)
                            ? _onContinue
                            : null,
                    child:
                        (travelProvider.isLoadingPremium ||
                                travelProvider.isLoadingInsuredInfo)
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : Text('Continue'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Consumer<ThemeProvider>(
      builder: (ctx, themeProvider, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: themeProvider.primaryColor, size: 32),
              const SizedBox(width: 16),
              Text(
                title,
                style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                  color: themeProvider.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildFromCountryField(
    BuildContext context,
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    final saudiArabia = travelProvider.countriesList.firstWhere(
      (country) =>
          country.countryCode == travelProvider.selectedFromCountryCode,
      orElse:
          () => TravelCountryItem(
            countryCode: '207',
            countryNameEn: 'Saudi Arabia',
            countryNameAr: 'السعودية',
          ),
    );
    final displayName =
        languageProvider.language == 'ar'
            ? (saudiArabia.countryNameAr ??
                saudiArabia.countryNameEn ??
                'Saudi Arabia')
            : (saudiArabia.countryNameEn ?? 'Saudi Arabia');
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Travel From'.tr(),
        prefixIcon: const Icon(
          Icons.location_on,
          color: AppColors.textSecondary,
        ),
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
        filled: true,
        fillColor: AppColors.surface.withOpacity(0.5),
      ),
      child: Text(
        displayName,
        style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
      ),
    );
  }
  Widget _buildToCountryDropdown(
    BuildContext context,
    TravelProvider travelProvider,
    LanguageProvider languageProvider, {
    FormFieldState<String>? field,
  }) {
    final countryItems =
        travelProvider.countriesList
            .where(
              (country) =>
                  country.countryCode != travelProvider.selectedFromCountryCode,
            )
            .map(
              (country) => DropdownItem(
                code: country.countryCode,
                descEn: country.countryNameEn ?? '',
                descAr: country.countryNameAr ?? country.countryNameEn ?? '',
              ),
            )
            .toList();
    return TravelBottomSheetDropdown(
      items: countryItems,
      selectedValue: travelProvider.selectedToCountryCode,
      label: 'Travel To'.tr(),
      hint: 'Select To Country'.tr(),
      isLoading: travelProvider.isLoading,
      onChanged: (value) {
        travelProvider.setSelectedToCountryCode(value);
        field?.didChange(value);
        Future.microtask(() {
          if (_formKey.currentState != null) {
            _formKey.currentState!.validate();
          }
        });
      },
      isEnabled: true,
      language: languageProvider.language,
      prefixIcon: const Icon(Icons.flight_land, color: AppColors.textSecondary),
      errorText: field?.errorText,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Select To Country'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildTripTypeDropdown(
    BuildContext context,
    TravelProvider travelProvider,
    LanguageProvider languageProvider, {
    FormFieldState<String>? field,
  }) {
    return TravelBottomSheetDropdown(
      items: travelProvider.tripTypeList,
      selectedValue: travelProvider.selectedTripTypeCode,
      label: 'Trip Type'.tr(),
      hint: 'Select Trip Type'.tr(),
      isLoading: travelProvider.isLoading,
      onChanged: (value) {
        travelProvider.setSelectedTripTypeCode(value);
        field?.didChange(value);
        Future.microtask(() {
          if (_formKey.currentState != null) {
            _formKey.currentState!.validate();
          }
        });
      },
      isEnabled: true,
      language: languageProvider.language,
      prefixIcon: const Icon(Icons.flight, color: AppColors.textSecondary),
      errorText: field?.errorText,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Select Trip Type'.tr();
        }
        return null;
      },
    );
  }
  Widget _buildCoverageTypeDropdown(
    BuildContext context,
    TravelProvider travelProvider,
    LanguageProvider languageProvider, {
    FormFieldState<String>? field,
  }) {
    final isEnabled = travelProvider.isCoverageTypeEnabled;
    return TravelBottomSheetDropdown(
      items: travelProvider.coverageTypeList,
      selectedValue: travelProvider.selectedCoverageTypeCode,
      label: 'Coverage Type'.tr(),
      hint:
          isEnabled
              ? 'Select Coverage Type'.tr()
              : 'Select Trip Type first'.tr(),
      isLoading: travelProvider.isLoading,
      onChanged:
          isEnabled
              ? (value) {
                travelProvider.setSelectedCoverageTypeCode(value);
                field?.didChange(value);
                Future.microtask(() {
                  if (_formKey.currentState != null) {
                    _formKey.currentState!.validate();
                  }
                });
              }
              : null,
      isEnabled: isEnabled,
      language: languageProvider.language,
      prefixIcon: const Icon(Icons.security, color: AppColors.textSecondary),
      errorText: field?.errorText,
      validator: (value) {
        if (!isEnabled) {
          return null;
        }
        if (value == null || value.isEmpty) {
          return 'Select Coverage Type'.tr();
        }
        return null;
      },
    );
  }
  Future<void> _showCustomDateInputDialog(
    BuildContext context, {
    required String label,
    required DateTime? selectedDate,
    required Function(DateTime) onDateSelected,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final textController = TextEditingController(
      text:
          selectedDate != null
              ? '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}'
              : '',
    );
    final formKey = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder:
          (context) => Directionality(
            textDirection: languageProvider.textDirection,
            child: AlertDialog(
              title: Text(label),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: textController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [DateInputFormatter()],
                      decoration: InputDecoration(
                        labelText: 'Date (DD/MM/YYYY)'.tr(),
                        hintText: 'DD/MM/YYYY'.tr(),
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a date'.tr();
                        }
                        final parts = value.split('/');
                        if (parts.length != 3) {
                          return 'Invalid date format. Use DD/MM/YYYY'.tr();
                        }
                        final day = int.tryParse(parts[0]);
                        final month = int.tryParse(parts[1]);
                        final year = int.tryParse(parts[2]);
                        if (day == null || month == null || year == null) {
                          return 'Invalid date format. Use DD/MM/YYYY'.tr();
                        }
                        if (month < 1 || month > 12) {
                          return 'Invalid month'.tr();
                        }
                        if (day < 1 || day > 31) {
                          return 'Invalid day'.tr();
                        }
                        try {
                          final date = DateTime(year, month, day);
                          if (date.isBefore(firstDate)) {
                            return 'Date must be after ${firstDate.day}/${firstDate.month}/${firstDate.year}'
                                .tr();
                          }
                          if (date.isAfter(lastDate)) {
                            return 'Date must be before ${lastDate.day}/${lastDate.month}/${lastDate.year}'
                                .tr();
                          }
                        } catch (e) {
                          return 'Invalid date'.tr();
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel'.tr()),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final parts = textController.text.split('/');
                      final day = int.parse(parts[0]);
                      final month = int.parse(parts[1]);
                      final year = int.parse(parts[2]);
                      final date = DateTime(year, month, day);
                      onDateSelected(date);
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text('Confirm'.tr()),
                ),
              ],
            ),
          ),
    );
  }
  Widget _buildDatePicker(
    BuildContext context, {
    Key? key,
    required String label,
    required DateTime? selectedDate,
    required Function(DateTime) onDateSelected,
    required DateTime firstDate,
    DateTime? lastDate,
  }) {
    return InkWell(
      key: key,
      onTap: () async {
        final now = DateTime.now();
        DateTime initialDate;
        if (selectedDate != null) {
          initialDate = selectedDate;
        } else if (label.contains('From') || label.contains('from')) {
          initialDate = firstDate;
        } else {
          initialDate = firstDate.isAfter(now) ? firstDate : now;
        }
        final minDate = firstDate.isBefore(now) ? now : firstDate;
        if (initialDate.isBefore(minDate)) {
          initialDate = minDate;
        }
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        final locale = languageProvider.locale;
        final maxDate = lastDate ?? now.add(const Duration(days: 365 * 2));
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: minDate,
          lastDate: maxDate,
          locale: locale,
          helpText: label,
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
          onDateSelected(picked);
        } else {
          await _showCustomDateInputDialog(
            context,
            label: label,
            selectedDate: selectedDate,
            onDateSelected: onDateSelected,
            firstDate: minDate,
            lastDate: maxDate,
          );
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          hintText: 'Select $label'.tr(),
          prefixIcon: const Icon(Icons.calendar_today),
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
        child: Consumer<TravelProvider>(
          builder: (context, provider, child) {
            final date =
                label.contains('From') || label.contains('from')
                    ? provider.travelFromDate
                    : provider.travelToDate;
            return Text(
              date != null
                  ? '${date.day}/${date.month}/${date.year}'
                  : 'Select $label',
              style: TextStyle(
                color:
                    date != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
              ),
            );
          },
        ),
      ),
    );
  }
  Widget _buildMemberCountersSection(
    BuildContext context,
    TravelProvider travelProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: CheckboxListTile(
            title: Text('Add Members'.tr()),
            subtitle: Text(
              'Include additional travelers in your travel insurance'.tr(),
            ),
            value: travelProvider.showAddMembers,
            tristate: false,
            onChanged: (value) {
              final newValue = value ?? false;
              travelProvider.setShowAddMembers(newValue);
              if (mounted) {
                setState(() {});
              }
              if (newValue == true) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _scrollToMemberCounters();
                  }
                });
              }
            },
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ),
        if (travelProvider.showAddMembers == true) ...[
          const SizedBox(height: 16),
          if (travelProvider.memberCategoryValidationError != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: AppColors.error, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      travelProvider.memberCategoryValidationError!,
                      style: TextStyle(color: AppColors.error, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Container(
            key: _memberCountersKey,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Column(
              children: [
                _buildCounterCard(
                  context,
                  icon: Icons.child_care,
                  category: AgeValidator.child,
                  ageRange: AgeValidator.getAgeRangeDescription(
                    AgeValidator.child,
                  ),
                  count: travelProvider.childCount,
                  color: AppColors.success,
                  onIncrement: () {
                    travelProvider.incrementChildCount();
                    setState(() {});
                    Future.microtask(() {
                      if (mounted) {
                        setState(() {});
                      }
                    });
                  },
                  onDecrement: () {
                    travelProvider.decrementChildCount();
                    setState(() {});
                    Future.microtask(() {
                      if (mounted) {
                        setState(() {});
                      }
                    });
                  },
                  canIncrement: true,
                  disabledHint: null,
                ),
                const SizedBox(height: 12),
                _buildCounterCard(
                  context,
                  icon: Icons.person,
                  category: AgeValidator.adult,
                  ageRange: AgeValidator.getAgeRangeDescription(
                    AgeValidator.adult,
                  ),
                  count: travelProvider.adultCount,
                  color: AppColors.primary,
                  onIncrement: () {
                    travelProvider.incrementAdultCount();
                    setState(() {});
                    Future.microtask(() {
                      if (mounted) {
                        setState(() {});
                      }
                    });
                  },
                  onDecrement: () {
                    travelProvider.decrementAdultCount();
                    setState(() {});
                    Future.microtask(() {
                      if (mounted) {
                        setState(() {});
                      }
                    });
                  },
                  canIncrement: true,
                  disabledHint: null,
                ),
                const SizedBox(height: 12),
                _buildCounterCard(
                  context,
                  icon: Icons.elderly,
                  category: AgeValidator.senior,
                  ageRange: AgeValidator.getAgeRangeDescription(
                    AgeValidator.senior,
                  ),
                  count: travelProvider.seniorCount,
                  color: AppColors.warning,
                  onIncrement: () {
                    travelProvider.incrementSeniorCount();
                    setState(() {});
                    Future.microtask(() {
                      if (mounted) {
                        setState(() {});
                      }
                    });
                  },
                  onDecrement: () {
                    travelProvider.decrementSeniorCount();
                    setState(() {});
                    Future.microtask(() {
                      if (mounted) {
                        setState(() {});
                      }
                    });
                  },
                  canIncrement: true,
                  disabledHint: null,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Members',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${travelProvider.totalMembersCount}',
                            style: Theme.of(
                              context,
                            ).textTheme.headlineMedium?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Icon(Icons.people, size: 32, color: AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
  void _scrollToMemberCounters() {
    if (!mounted) return;
    final context = _memberCountersKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        alignment: 0.1,
      );
    }
  }
  Widget _buildCounterCard(
    BuildContext context, {
    required IconData icon,
    required String category,
    required String ageRange,
    required int count,
    required Color color,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    bool canIncrement = true,
    String? disabledHint,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ageRange,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  color: count > 0 ? color : AppColors.disabled,
                  onPressed: count > 0 ? onDecrement : null,
                  iconSize: 28,
                ),
                Container(
                  width: 40,
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  color: canIncrement ? color : AppColors.disabled,
                  onPressed: canIncrement ? onIncrement : null,
                  iconSize: 28,
                ),
              ],
            ),
            if (disabledHint != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      disabledHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}