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
import 'widgets/custom_dropdown.dart';
import 'widgets/traveller_counter.dart';
import '../models/travel_ddl_response.dart';
import '../models/motor_ddl_response.dart';

class TravelScreen extends StatefulWidget {
  const TravelScreen({super.key});

  @override
  State<TravelScreen> createState() => _TravelScreenState();
}

class _TravelScreenState extends State<TravelScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Load data after the first frame to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    
    if (regNo != null && iqamaNo != null) {
      travelProvider.loadDropdownData(
        regNo: regNo,
        insuredIdNo: iqamaNo,
      );
    }
  }

  Future<void> _getQuote() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // For now, navigate to premium screen
    // In a full implementation, you would call the premium API here
    if (mounted) {
      context.go('/travel-premium');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, TravelProvider>(
      builder: (context, languageProvider, themeProvider, travelProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/dashboard',
                ),
              ),
              title: const Text('Travel Insurance'),
            ),
            body: travelProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : travelProvider.errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              travelProvider.errorMessage!,
                              style: const TextStyle(color: AppColors.error),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadData,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                                  children: [
                                    _buildSectionHeader(
                                      'Travel Insurance',
                                      Icons.flight_takeoff,
                                    ),
                                    const SizedBox(height: 24),
                                    
                                    // Destination Dropdown
                                    _buildDestinationDropdown(travelProvider, languageProvider),
                                    const SizedBox(height: 16),
                                    
                                    // Trip Type Dropdown
                                    _buildTripTypeDropdown(travelProvider, languageProvider),
                                    const SizedBox(height: 16),
                                    
                                    // Coverage Type Dropdown (disabled for single trip)
                                    if (travelProvider.selectedTravelPlanTypeCode != null)
                                      _buildCoverageTypeDropdown(travelProvider, languageProvider),
                                    if (travelProvider.selectedTravelPlanTypeCode != null)
                                      const SizedBox(height: 16),
                                    
                                    // From Date
                                    _buildDatePicker(
                                      label: 'From Date',
                                      selectedDate: travelProvider.travelFromDate,
                                      onDateSelected: (date) {
                                        travelProvider.setTravelFromDate(date);
                                      },
                                      firstDate: DateTime.now(),
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // To Date
                                    _buildDatePicker(
                                      label: 'To Date',
                                      selectedDate: travelProvider.travelToDate,
                                      onDateSelected: (date) {
                                        travelProvider.setTravelToDate(date);
                                      },
                                      firstDate: travelProvider.travelFromDate != null
                                          ? travelProvider.travelFromDate!.add(const Duration(days: 1))
                                          : DateTime.now().add(const Duration(days: 1)),
                                    ),
                                    const SizedBox(height: 24),
                                    
                                    // Travellers Section
                                    _buildTravellersSection(travelProvider),
                                  ],
                                ),
                              ),
                            ),
                            // Navigation Buttons
                            _buildNavigationButtons(context, travelProvider),
                          ],
                        ),
                      ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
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
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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

  Widget _buildDestinationDropdown(
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    // Convert zone list to dropdown items
    final zoneItems = travelProvider.filteredZoneList
        .map((zone) => DropdownItem(
              code: zone.code,
              descEn: zone.descEn,
              descAr: zone.descAr,
            ))
        .toList();

    return CustomDropdown(
      items: zoneItems,
      selectedValue: travelProvider.selectedZoneCode,
      label: 'Destination',
      hint: 'Select Destination',
      isLoading: travelProvider.isLoading,
      onChanged: travelProvider.setSelectedZoneCode,
      language: languageProvider.language,
    );
  }

  Widget _buildTripTypeDropdown(
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    // Convert travel plan type list to dropdown items
    final planItems = travelProvider.travelPlanTypeList
        .map((plan) => DropdownItem(
              code: plan.planCode,
              descEn: plan.planDescEn,
              descAr: plan.planDescAr,
            ))
        .toList();

    return CustomDropdown(
      items: planItems,
      selectedValue: travelProvider.selectedTravelPlanTypeCode,
      label: 'Trip Type',
      hint: 'Select Trip Type',
      isLoading: travelProvider.isLoading,
      onChanged: travelProvider.setSelectedTravelPlanTypeCode,
      language: languageProvider.language,
    );
  }

  Widget _buildCoverageTypeDropdown(
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
  ) {
    final isDisabled = travelProvider.isSingleTrip;

    return CustomDropdown(
      items: travelProvider.coverageTypeOptions,
      selectedValue: travelProvider.selectedCoverageTypeCode,
      label: 'Coverage Type',
      hint: isDisabled ? 'Not available for single trip' : 'Select Coverage Type',
      isLoading: travelProvider.isLoading,
      onChanged: isDisabled ? null : travelProvider.setSelectedCoverageTypeCode,
      language: languageProvider.language,
      isEnabled: !isDisabled,
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? selectedDate,
    required Function(DateTime) onDateSelected,
    required DateTime firstDate,
  }) {
    return InkWell(
      onTap: () async {
        // Determine initial date and valid date range
        final now = DateTime.now();
        final initialDate = selectedDate ?? 
            (label == 'To Date' && firstDate.isAfter(now) ? firstDate : now);
        final minDate = firstDate.isBefore(now) ? now : firstDate;
        
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: minDate,
          lastDate: now.add(const Duration(days: 365 * 2)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onDateSelected(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          hintText: 'Select $label',
          prefixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.borderFocused,
              width: 2,
            ),
          ),
        ),
        child: Text(
          selectedDate != null
              ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
              : 'Select $label',
          style: TextStyle(
            color: selectedDate != null
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildTravellersSection(TravelProvider travelProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
              Text(
                'Travellers',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${travelProvider.totalTravellers}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TravellerCounter(
          title: 'Adults',
          ageRange: 'Age between 16 to 70 years',
          count: travelProvider.adultCount,
          onDecrement: travelProvider.decrementAdult,
          onIncrement: travelProvider.incrementAdult,
        ),
        const SizedBox(height: 12),
        TravellerCounter(
          title: 'Children',
          ageRange: 'Age from 3 months to 16 years',
          count: travelProvider.childrenCount,
          onDecrement: travelProvider.decrementChildren,
          onIncrement: travelProvider.incrementChildren,
        ),
        const SizedBox(height: 12),
        TravellerCounter(
          title: 'Travel Age 70 Plus',
          ageRange: 'Age between 71 to 75 years',
          count: travelProvider.age70PlusCount,
          onDecrement: travelProvider.decrementAge70Plus,
          onIncrement: travelProvider.incrementAge70Plus,
        ),
        const SizedBox(height: 12),
        TravellerCounter(
          title: 'Travel Age 76 Plus',
          ageRange: 'Age between 76 to 79 years',
          count: travelProvider.age76PlusCount,
          onDecrement: travelProvider.decrementAge76Plus,
          onIncrement: travelProvider.incrementAge76Plus,
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(BuildContext context, TravelProvider travelProvider) {
    return Container(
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
                fallbackRoute: '/dashboard',
              ),
              child: const Text('Back'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: travelProvider.isFormValid ? _getQuote : null,
              child: const Text('Get Quote'),
            ),
          ),
        ],
      ),
    );
  }
}

