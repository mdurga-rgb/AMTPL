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
import '../models/travel_ddl_response.dart';
import '../models/motor_ddl_response.dart';

class TravelFormScreen extends StatefulWidget {
  const TravelFormScreen({super.key});

  @override
  State<TravelFormScreen> createState() => _TravelFormScreenState();
}

class _TravelFormScreenState extends State<TravelFormScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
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

  void _getMembers() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    if (travelProvider.isTravelFormValid) {
      if (mounted) {
        context.go('/travel-members');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: AppColors.error,
        ),
      );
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

                                    // Travel From Country
                                    _buildCountryDropdown(
                                      travelProvider,
                                      languageProvider,
                                      'Travel From',
                                      travelProvider.selectedCountryFromCode,
                                      travelProvider.setSelectedCountryFromCode,
                                    ),
                                    const SizedBox(height: 16),

                                    // Destination Country
                                    _buildCountryDropdown(
                                      travelProvider,
                                      languageProvider,
                                      'Destination',
                                      travelProvider.selectedCountryToCode,
                                      travelProvider.setSelectedCountryToCode,
                                    ),
                                    const SizedBox(height: 16),

                                    // From Date (restrict to current date + 1 day onward)
                                    _buildDatePicker(
                                      label: 'Travel From Date',
                                      selectedDate: travelProvider.travelFromDate,
                                      onDateSelected: (date) {
                                        travelProvider.setTravelFromDate(date);
                                      },
                                      firstDate: DateTime.now().add(const Duration(days: 1)),
                                    ),
                                    const SizedBox(height: 16),

                                    // To Date
                                    _buildDatePicker(
                                      label: 'Travel To Date',
                                      selectedDate: travelProvider.travelToDate,
                                      onDateSelected: (date) {
                                        travelProvider.setTravelToDate(date);
                                      },
                                      firstDate: travelProvider.travelFromDate != null
                                          ? travelProvider.travelFromDate!.add(const Duration(days: 1))
                                          : DateTime.now().add(const Duration(days: 2)),
                                    ),
                                    // Display travel days if both dates are selected
                                    if (travelProvider.travelFromDate != null && travelProvider.travelToDate != null) ...[
                                      const SizedBox(height: 16),
                                      Container(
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
                                            Text(
                                              'Travel Days: ${travelProvider.travelToDate!.difference(travelProvider.travelFromDate!).inDays + 1}',
                                              style: TextStyle(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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
                                        fallbackRoute: '/dashboard',
                                      ),
                                      child: const Text('Back'),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: travelProvider.isTravelFormValid
                                          ? _getMembers
                                          : null,
                                      child: const Text('Get Members'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  Widget _buildCountryDropdown(
    TravelProvider travelProvider,
    LanguageProvider languageProvider,
    String label,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    // Convert countries list to dropdown items
    final countryItems = travelProvider.countriesList
        .map((country) => DropdownItem(
              code: country.countryCode,
              descEn: country.countryNameEn,
              descAr: country.countryNameAr,
            ))
        .toList();

    return CustomDropdown(
      items: countryItems,
      selectedValue: selectedValue,
      label: label,
      hint: 'Select $label',
      isLoading: travelProvider.isLoading,
      onChanged: onChanged,
      language: languageProvider.language,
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
        final now = DateTime.now();
        // For Travel From Date, use firstDate (tomorrow) as initial if no date selected
        // For Travel To Date, use firstDate or now, whichever is later
        DateTime initialDate;
        if (selectedDate != null) {
          initialDate = selectedDate;
        } else if (label.contains('From') || label.contains('from')) {
          // Travel From Date - start from tomorrow (firstDate)
          initialDate = firstDate;
        } else {
          // Travel To Date - use firstDate if it's after now, otherwise use now
          initialDate = firstDate.isAfter(now) ? firstDate : now;
        }
        
        // Ensure firstDate is not before today
        final minDate = firstDate.isBefore(now) ? now : firstDate;
        
        // Ensure initialDate is not before minDate
        if (initialDate.isBefore(minDate)) {
          initialDate = minDate;
        }

        final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
        final locale = languageProvider.locale;
        
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: minDate,
          lastDate: now.add(const Duration(days: 365 * 2)),
          locale: locale, // Add locale for RTL support
          builder: (context, child) {
            return Directionality(
              textDirection: languageProvider.textDirection,
              child: Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                        primary: AppColors.primary,
                      ),
                ),
                child: child!,
              ),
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
}


