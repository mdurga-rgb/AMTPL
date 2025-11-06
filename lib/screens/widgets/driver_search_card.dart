import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../config/theme.dart';
import '../../models/risk_details_request.dart';
import '../../models/driver_details_request.dart';
import '../../core/services/driver_details_service.dart';
import '../../core/providers/auth_provider.dart';

class DriverSearchCard extends StatefulWidget {
  final Function(AdditionalDriver)? onDriverFound;
  final bool isLoading;
  final String? errorMessage;

  const DriverSearchCard({
    super.key,
    this.onDriverFound,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<DriverSearchCard> createState() => _DriverSearchCardState();
}

class _DriverSearchCardState extends State<DriverSearchCard> {
  final TextEditingController _driverIdController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  AdditionalDriver? _searchResult;
  bool _isSearching = false;

  @override
  void dispose() {
    _driverIdController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  void _searchDriver() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSearching = true;
    });

    try {
      // Get JWT token from auth provider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jwtToken = authProvider.token;

      if (jwtToken == null) {
        throw Exception('No authentication token found');
      }

      // Create request
      final request = DriverDetailsRequest(
        driverId: _driverIdController.text,
        dob: _dobController.text,
      );

      // Make API call
      print(
        '🔍 [DRIVER_SEARCH] ========== START DRIVER SEARCH API CALL ==========',
      );
      print('🔍 [DRIVER_SEARCH] Request: ${request.toJson()}');
      print('🔍 [DRIVER_SEARCH] DriverId: ${request.driverId}');
      print('🔍 [DRIVER_SEARCH] DOB: ${request.dob}');

      final response = await DriverDetailsService.getDriverDetails(
        request: request,
      );

      print('🔍 [DRIVER_SEARCH] ========== API RESPONSE RECEIVED ==========');
      print('🔍 [DRIVER_SEARCH] success: ${response.success}');
      print('🔍 [DRIVER_SEARCH] error: ${response.error}');
      print('🔍 [DRIVER_SEARCH] data: ${response.data}');

      if (mounted) {
        setState(() {
          _isSearching = false;
        });

        if (response.success && response.data != null) {
          print('✅ [DRIVER_SEARCH] Driver found successfully');
          print('🔍 [DRIVER_SEARCH] Parsing driver data:');
          print('  - driverNameEng: ${response.data?.driverNameEng}');
          print('  - driverNameAr: ${response.data?.driverNameAr}');
          print('  - licenseExpiryDate: ${response.data?.licenseExpiryDate}');
          print('  - dob: ${response.data?.dob}');
          print('  - mobileNo: ${response.data?.mobileNo}');
          print('  - emailId: ${response.data?.emailId}');

          // Convert API response to AdditionalDriver
          final driver = AdditionalDriver(
            driverId: response.data?.driverId,
            dateOfBirth: response.data?.dob,
            driverNameArabic: response.data?.driverNameAr,
            driverNameEnglish: response.data?.driverNameEng ?? '',
            isMainDriver: false,
            licenseExpiryDate: response.data?.licenseExpiryDate,
            relationWithInsured: null, // Not provided by API
          );

          print(
            '🔍 [DRIVER_SEARCH] Created AdditionalDriver: ${driver.driverNameEnglish} / ${driver.driverNameArabic}',
          );

          setState(() {
            _searchResult = driver;
          });

          print('✅ [DRIVER_SEARCH] ========== END DRIVER SEARCH ==========');
        } else {
          print('❌ [DRIVER_SEARCH] API call failed: ${response.error}');
          print('❌ [DRIVER_SEARCH] Response success: ${response.success}');
          print('❌ [DRIVER_SEARCH] Response data: ${response.data}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.error ?? 'Failed to get driver details'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ [DRIVER_SEARCH] Error: $e');
      if (mounted) {
        setState(() {
          _isSearching = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _addDriver() {
    if (_searchResult != null) {
      widget.onDriverFound?.call(_searchResult!);
      _clearForm();
    }
  }

  void _clearForm() {
    _driverIdController.clear();
    _dobController.clear();
    setState(() {
      _searchResult = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Ionicons.search, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Search Driver',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Driver ID (numeric only)
            TextFormField(
              controller: _driverIdController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                labelText: 'Driver ID *',
                hintText: 'Enter driver ID',
                prefixIcon: const Icon(Icons.badge),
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
                  borderSide: const BorderSide(color: AppColors.borderFocused),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Driver ID is required';
                }
                if (!RegExp(r'^\d+$').hasMatch(value)) {
                  return 'Driver ID must contain only numbers';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Date of Birth
            TextFormField(
              controller: _dobController,
              decoration: InputDecoration(
                labelText: 'Date of Birth (Hijri) *',
                hintText: 'DD/MM/YYYY',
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
                  borderSide: const BorderSide(color: AppColors.borderFocused),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Date of Birth is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Search Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSearching ? null : _searchDriver,
                icon:
                    _isSearching
                        ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.background,
                            ),
                          ),
                        )
                        : const Icon(Ionicons.search),
                label: Text(_isSearching ? 'Searching...' : 'Search Driver'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            // Search Results
            if (_searchResult != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Driver Found:',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildResultRow(
                      'Name (Arabic)',
                      _searchResult!.driverNameArabic,
                    ),
                    _buildResultRow(
                      'Name (English)',
                      _searchResult!.driverNameEnglish,
                    ),
                    _buildResultRow(
                      'License Expiry',
                      _searchResult!.licenseExpiryDate,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _clearForm,
                            child: const Text('Clear'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _addDriver,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                            ),
                            child: const Text('Add Driver'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            // Error Message
            if (widget.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.errorMessage!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
