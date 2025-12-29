import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/domestic_helper_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/form_helper.dart';
import '../../widgets/language_toggle_button.dart';
import '../widgets/custom_dropdown.dart';
import '../widgets/expandable_section.dart';
import '../../models/domestic_helper/beneficiary_model.dart';
import '../../models/domestic_helper/coverage_model.dart';
import '../../models/domestic_helper/domestic_helper_details_response.dart'
    as details_response;
class DomesticHelperCoveragesScreen extends StatefulWidget {
  const DomesticHelperCoveragesScreen({super.key});
  @override
  State<DomesticHelperCoveragesScreen> createState() =>
      _DomesticHelperCoveragesScreenState();
}
class _DomesticHelperCoveragesScreenState
    extends State<DomesticHelperCoveragesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _claimYearController = TextEditingController();
  final _claimDetailsController = TextEditingController();
  final _claimAmountController = TextEditingController();
  bool _hasValidationBeenAttempted = false;
  @override
  void initState() {
    super.initState();
  }
  @override
  void dispose() {
    _claimYearController.dispose();
    _claimDetailsController.dispose();
    _claimAmountController.dispose();
    super.dispose();
  }
  void _showAddBeneficiaryDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddBeneficiaryBottomSheet(),
    );
  }
  void _showViewBeneficiaries() {
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    if (provider.beneficiaries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No beneficiaries added'.tr()),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(Icons.people, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Beneficiary Details'.tr()),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: provider.beneficiaries.length,
                itemBuilder: (context, index) {
                  final beneficiary = provider.beneficiaries[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Icon(Icons.person, color: AppColors.primary),
                      ),
                      title: Text(
                        beneficiary.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${'Relationship'.tr()}: ${beneficiary.relationship}',
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${'Contact'.tr()}: ${beneficiary.contactNumber}',
                            ),
                            const SizedBox(height: 4),
                            Text('${'Email'.tr()}: ${beneficiary.emailId}'),
                            const SizedBox(height: 4),
                            Text('${'Address'.tr()}: ${beneficiary.address}'),
                          ],
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.error),
                        onPressed: () {
                          provider.removeBeneficiary(index);
                          Navigator.of(context).pop();
                          if (provider.beneficiaries.isNotEmpty) {
                            _showViewBeneficiaries();
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Close'.tr()),
              ),
            ],
          ),
    );
  }
  void _showAddClaimDialog() {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    _claimYearController.clear();
    _claimDetailsController.clear();
    _claimAmountController.clear();
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(Icons.add_circle_outline, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Please Provide Claim Details'.tr(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _claimYearController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      label: FormHelper.buildRequiredLabel(
                        context,
                        'Year'.tr(),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      prefixIcon: const Icon(Icons.calendar_today),
                      errorText:
                          _claimYearController.text.isEmpty &&
                                  _claimYearController.text.isNotEmpty
                              ? ('Required'.tr())
                              : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _claimDetailsController,
                    decoration: InputDecoration(
                      labelText: 'Claim Details'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      prefixIcon: const Icon(Icons.description),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _claimAmountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      label: FormHelper.buildRequiredLabel(
                        context,
                        'Claim Amount'.tr(),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      prefixIcon: const Icon(Icons.attach_money),
                      errorText:
                          _claimAmountController.text.isEmpty &&
                                  _claimAmountController.text.isNotEmpty
                              ? ('Required'.tr())
                              : null,
                    ),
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
                  if (_claimYearController.text.isEmpty ||
                      _claimAmountController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please fill required fields'.tr()),
                        backgroundColor: AppColors.error,
                      ),
                    );
                    return;
                  }
                  final provider = Provider.of<DomesticHelperProvider>(
                    context,
                    listen: false,
                  );
                  provider.addClaimDetail(
                    ClaimDetail(
                      year: _claimYearController.text,
                      details: _claimDetailsController.text,
                      amount: _claimAmountController.text,
                    ),
                  );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Claim added'.tr()),
                      backgroundColor: AppColors.statusActive,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text('Add Claim'.tr()),
              ),
            ],
          ),
    );
  }
  void _onNext() {
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    final unselectedMainCovers = provider.getUnselectedMainCoverages();
    if (unselectedMainCovers.isNotEmpty) {
      setState(() {
        _hasValidationBeenAttempted = true;
      });
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.error,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Main Coverages Required'.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Please select a value for all main coverages before proceeding:'
                        .tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...unselectedMainCovers.map(
                    (cover) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '• ',
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? cover.coverDescriptionAr
                                  : cover.coverDescription,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('OK'.tr()),
                  ),
                ),
              ],
            ),
      );
      return;
    }
    final List<String> missingQuestions = [];
    if (provider.hasClaimsInLastFiveYears == null) {
      missingQuestions.add('Do you have claims in last five years?'.tr());
    }
    if (provider.hasProposalDeclined == null) {
      missingQuestions.add(
        'Has any proposal for insurance ever been declined or has such insurance been cancelled or enabled, refused, or special terms imposed?'
            .tr(),
      );
    }
    if (provider.isPoliticalPerson == null) {
      missingQuestions.add(
        'Are you a political person or holding a high position in the government?'
            .tr(),
      );
    }
    if (missingQuestions.isNotEmpty) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.error,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Required Questions'.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Please answer all questions before proceeding:'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...missingQuestions.map(
                    (question) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '• ',
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              question,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('OK'.tr()),
                  ),
                ),
              ],
            ),
      );
      return;
    }
    if (provider.hasCompensationSelected && provider.beneficiaries.isEmpty) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.error,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Add Beneficiary Details'.tr(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Text(
                'Please add at least one beneficiary before proceeding.'.tr(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('OK'.tr()),
                  ),
                ),
              ],
            ),
      );
      return;
    }
    context.go('/domestic-helper-premium');
  }
  Widget _buildCoverageRow(
    BuildContext context,
    details_response.DHCoverDetails cover,
    String? selectedSum,
    Function(String?) onChanged,
    bool isArabic, {
    bool showError = false,
  }) {
    final isUnselected =
        cover.isMandatory &&
        (selectedSum == null || selectedSum == 'None' || selectedSum.isEmpty);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              showError && isUnselected
                  ? AppColors.error.withOpacity(0.5)
                  : AppColors.border.withOpacity(0.3),
          width: showError && isUnselected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  isArabic ? cover.coverDescriptionAr : cover.coverDescription,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
              if (cover.isMandatory)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Required'.tr(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
          if (showError && isUnselected) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.error_outline, size: 16, color: AppColors.error),
                const SizedBox(width: 4),
                Text(
                  'Please select a value'.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.start,
            children: [
              _buildRadioOption(
                context,
                cover.sumInsured1,
                selectedSum == cover.sumInsured1,
                () => onChanged(cover.sumInsured1),
                isArabic,
              ),
              _buildRadioOption(
                context,
                cover.sumInsured2,
                selectedSum == cover.sumInsured2,
                () => onChanged(cover.sumInsured2),
                isArabic,
              ),
              _buildRadioOption(
                context,
                cover.sumInsured3,
                selectedSum == cover.sumInsured3,
                () => onChanged(cover.sumInsured3),
                isArabic,
              ),
              _buildRadioOption(
                context,
                cover.sumInsured4,
                selectedSum == cover.sumInsured4,
                () => onChanged(cover.sumInsured4),
                isArabic,
              ),
              if (!cover.isMandatory)
                _buildRadioOption(
                  context,
                  'None',
                  selectedSum == 'None' || selectedSum == null,
                  () => onChanged('None'),
                  isArabic,
                ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildRadioOption(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
    bool isArabic,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  isSelected
                      ? AppColors.primary
                      : AppColors.border.withOpacity(0.3),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                    width: 2,
                  ),
                  color: isSelected ? AppColors.primary : Colors.transparent,
                ),
                child:
                    isSelected
                        ? Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
              ),
              const SizedBox(width: 12),
              Text(
                label == 'None' ? ('None'.tr()) : 'SR $label',
                style: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, DomesticHelperProvider>(
      builder: (context, languageProvider, themeProvider, provider, child) {
        final isArabic = languageProvider.language == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  context.go('/domestic-helper');
                },
              ),
              title: Text('Coverages'.tr()),
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            if (provider.mainCoverages.isNotEmpty)
                              Card(
                                elevation: 4,
                                shadowColor: AppColors.shadowLight.withOpacity(
                                  0.15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: AppColors.border.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                margin: const EdgeInsets.only(bottom: 20),
                                child: ExpandableSection(
                                  title: 'Main Coverage (Required)'.tr(),
                                  icon: Icons.shield,
                                  initiallyExpanded: true,
                                  margin: EdgeInsets.zero,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      children:
                                          provider.mainCoverages.map((cover) {
                                            return _buildCoverageRow(
                                              context,
                                              cover,
                                              provider.getSelectedSum(
                                                cover.covercode,
                                              ),
                                              (sum) {
                                                provider.setCoverageSum(
                                                  cover.covercode,
                                                  sum,
                                                );
                                                if (_hasValidationBeenAttempted) {
                                                  setState(() {
                                                    _hasValidationBeenAttempted =
                                                        false;
                                                  });
                                                }
                                              },
                                              isArabic,
                                              showError:
                                                  _hasValidationBeenAttempted,
                                            );
                                          }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                            if (provider.additionalCoverages.isNotEmpty)
                              Card(
                                elevation: 4,
                                shadowColor: AppColors.shadowLight.withOpacity(
                                  0.15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: AppColors.border.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                margin: const EdgeInsets.only(bottom: 20),
                                child: ExpandableSection(
                                  title: 'Additional Coverage'.tr(),
                                  icon: Icons.add_circle_outline,
                                  initiallyExpanded: true,
                                  margin: EdgeInsets.zero,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      children:
                                          provider.additionalCoverages.map((
                                            cover,
                                          ) {
                                            return _buildCoverageRow(
                                              context,
                                              cover,
                                              provider.getSelectedSum(
                                                cover.covercode,
                                              ),
                                              (sum) {
                                                provider.setCoverageSum(
                                                  cover.covercode,
                                                  sum,
                                                );
                                              },
                                              isArabic,
                                            );
                                          }).toList(),
                                    ),
                                  ),
                                ),
                              ),
                            if (provider.compensationCoverages.isNotEmpty)
                              Card(
                                elevation: 4,
                                shadowColor: AppColors.shadowLight.withOpacity(
                                  0.15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: AppColors.border.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                margin: const EdgeInsets.only(bottom: 20),
                                child: ExpandableSection(
                                  title: 'Compensation Benefits'.tr(),
                                  icon: Icons.monetization_on,
                                  initiallyExpanded: true,
                                  margin: EdgeInsets.zero,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      children: [
                                        ...provider.compensationCoverages.map((
                                          cover,
                                        ) {
                                          return _buildCoverageRow(
                                            context,
                                            cover,
                                            provider.getSelectedSum(
                                              cover.covercode,
                                            ),
                                            (sum) {
                                              provider.setCoverageSum(
                                                cover.covercode,
                                                sum,
                                              );
                                            },
                                            isArabic,
                                          );
                                        }),
                                        if (provider
                                            .hasCompensationSelected) ...[
                                          const SizedBox(height: 20),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.people,
                                                color: AppColors.primary,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Beneficiaries'.tr(),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors.primary,
                                                    ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ElevatedButton.icon(
                                                  onPressed:
                                                      _showAddBeneficiaryDialog,
                                                  icon: const Icon(
                                                    Icons.add,
                                                    size: 18,
                                                  ),
                                                  label: Text(
                                                    'Add Beneficiary'.tr(),
                                                  ),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        AppColors.primary,
                                                    foregroundColor:
                                                        Colors.white,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 12,
                                                        ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: OutlinedButton.icon(
                                                  onPressed:
                                                      _showViewBeneficiaries,
                                                  icon: const Icon(
                                                    Icons.visibility,
                                                    size: 18,
                                                  ),
                                                  label: Text(
                                                    'View Details'.tr(),
                                                  ),
                                                  style: OutlinedButton.styleFrom(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 12,
                                                        ),
                                                    side: BorderSide(
                                                      color: AppColors.primary,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (provider
                                              .beneficiaries
                                              .isNotEmpty) ...[
                                            const SizedBox(height: 12),
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: AppColors.statusActive
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.info_outline,
                                                    color:
                                                        AppColors.statusActive,
                                                    size: 18,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '${provider.beneficiaries.length} ${'beneficiary(ies) added'.tr()}',
                                                    style: TextStyle(
                                                      color:
                                                          AppColors
                                                              .statusActive,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            if (provider.compensationCoverages.isNotEmpty)
                              const SizedBox(height: 20),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ExpandableSection(
                                title: 'Questions'.tr(),
                                icon: Icons.help_outline,
                                initiallyExpanded: true,
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    children: [
                                      _buildQuestionCard(
                                        context,
                                        'Do you have claims in last five years?'
                                            .tr(),
                                        provider.hasClaimsInLastFiveYears,
                                        (value) {
                                          provider.setHasClaimsInLastFiveYears(
                                            value,
                                          );
                                        },
                                        isArabic,
                                        isRequired: true,
                                      ),
                                      if (provider.hasClaimsInLastFiveYears ==
                                          true) ...[
                                        const SizedBox(height: 16),
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceVariant,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'Claim Details'.tr(),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                  ElevatedButton.icon(
                                                    onPressed:
                                                        _showAddClaimDialog,
                                                    icon: const Icon(
                                                      Icons.add,
                                                      size: 18,
                                                    ),
                                                    label: Text('Add'.tr()),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          AppColors.primary,
                                                      foregroundColor:
                                                          Colors.white,
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 8,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (provider
                                                  .claimDetails
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 16),
                                                ...provider.claimDetails.asMap().entries.map((
                                                  entry,
                                                ) {
                                                  return Card(
                                                    margin:
                                                        const EdgeInsets.only(
                                                          bottom: 8,
                                                        ),
                                                    elevation: 1,
                                                    child: ListTile(
                                                      leading: Icon(
                                                        Icons.calendar_today,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                      title: Text(
                                                        '${'Year'.tr()}: ${entry.value.year}',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      subtitle: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          if (entry
                                                                  .value
                                                                  .details
                                                                  ?.isNotEmpty ==
                                                              true)
                                                            Text(
                                                              '${'Details'.tr()}: ${entry.value.details}',
                                                            ),
                                                          if (entry
                                                                  .value
                                                                  .amount
                                                                  ?.isNotEmpty ==
                                                              true)
                                                            Text(
                                                              '${'Amount'.tr()}: ${entry.value.amount}',
                                                            ),
                                                        ],
                                                      ),
                                                      trailing: IconButton(
                                                        icon: const Icon(
                                                          Icons.delete,
                                                          color:
                                                              AppColors.error,
                                                        ),
                                                        onPressed: () {
                                                          provider
                                                              .removeClaimDetail(
                                                                entry.key,
                                                              );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                                }),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 16),
                                      _buildQuestionCard(
                                        context,
                                        'Has any proposal for insurance ever been declined or has such insurance been cancelled or enabled, refused, or special terms imposed?'
                                            .tr(),
                                        provider.hasProposalDeclined,
                                        (value) {
                                          provider.setHasProposalDeclined(
                                            value,
                                          );
                                        },
                                        isArabic,
                                        isRequired: true,
                                      ),
                                      const SizedBox(height: 16),
                                      _buildQuestionCard(
                                        context,
                                        'Are you a political person or holding a high position in the government?'
                                            .tr(),
                                        provider.isPoliticalPerson,
                                        (value) {
                                          provider.setIsPoliticalPerson(value);
                                        },
                                        isArabic,
                                        isRequired: true,
                                      ),
                                      if (provider.isPoliticalPerson ==
                                          true) ...[
                                        const SizedBox(height: 16),
                                        CustomDropdown(
                                          label: 'Higher Position'.tr(),
                                          items: provider.higherPositionsList,
                                          selectedValue:
                                              provider.higherPositionCode,
                                          language: languageProvider.language,
                                          onChanged: (value) {
                                            provider.setHigherPositionCode(
                                              value,
                                            );
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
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
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadowLight,
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                context.go('/domestic-helper');
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(color: AppColors.primary),
                              ),
                              child: Text('BACK'.tr()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _onNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: Text('NEXT'.tr()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildQuestionCard(
    BuildContext context,
    String question,
    bool? currentValue,
    Function(bool?) onChanged,
    bool isArabic, {
    bool isRequired = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  question,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
              if (isRequired) ...[
                const SizedBox(width: 4),
                Text(
                  '*',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => onChanged(true),
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color:
                          currentValue == true
                              ? AppColors.primary.withOpacity(0.12)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          currentValue == true
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color:
                              currentValue == true
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Yes'.tr(),
                          style: TextStyle(
                            color:
                                currentValue == true
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                            fontWeight:
                                currentValue == true
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => onChanged(false),
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color:
                          currentValue == false
                              ? AppColors.primary.withOpacity(0.12)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          currentValue == false
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color:
                              currentValue == false
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'No'.tr(),
                          style: TextStyle(
                            color:
                                currentValue == false
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                            fontWeight:
                                currentValue == false
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
class _AddBeneficiaryBottomSheet extends StatefulWidget {
  const _AddBeneficiaryBottomSheet();
  @override
  State<_AddBeneficiaryBottomSheet> createState() =>
      _AddBeneficiaryBottomSheetState();
}
class _AddBeneficiaryBottomSheetState
    extends State<_AddBeneficiaryBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  String? _selectedRelationship;
  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }
  void _handleSave() {
    final provider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    if (_nameController.text.isEmpty ||
        _selectedRelationship == null ||
        _selectedRelationship!.isEmpty ||
        _contactController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill all fields'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    provider.addBeneficiary(
      Beneficiary(
        name: _nameController.text,
        relationship: _selectedRelationship!,
        contactNumber: _contactController.text,
        emailId: _emailController.text,
        address: _addressController.text,
      ),
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Beneficiary added'.tr()),
        backgroundColor: AppColors.statusActive,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, DomesticHelperProvider>(
      builder: (context, languageProvider, provider, child) {
        final isArabic = languageProvider.language == 'ar';
        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewPadding.bottom,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person_add, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Beneficiary Details'.tr(),
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            enabled: true,
                            decoration: InputDecoration(
                              label: FormHelper.buildRequiredLabel(
                                context,
                                'Name'.tr(),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceVariant,
                              prefixIcon: const Icon(Icons.person),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Required'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          CustomDropdown(
                            label: 'Relationship'.tr(),
                            items: provider.relationList,
                            selectedValue: _selectedRelationship,
                            language: languageProvider.language,
                            isRequired: true,
                            isEnabled: true,
                            hint: 'Select Relationship'.tr(),
                            onChanged: (value) {
                              setState(() {
                                _selectedRelationship = value;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _contactController,
                            enabled: true,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              label: FormHelper.buildRequiredLabel(
                                context,
                                'Contact Number'.tr(),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceVariant,
                              prefixIcon: const Icon(Icons.phone),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Required'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            enabled: true,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              label: FormHelper.buildRequiredLabel(
                                context,
                                'Email ID'.tr(),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceVariant,
                              prefixIcon: const Icon(Icons.email),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Required'.tr();
                              }
                              if (!value.contains('@')) {
                                return 'Invalid email'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _addressController,
                            enabled: true,
                            decoration: InputDecoration(
                              label: FormHelper.buildRequiredLabel(
                                context,
                                'Address'.tr(),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceVariant,
                              prefixIcon: const Icon(Icons.home),
                            ),
                            maxLines: 3,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Required'.tr();
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(color: AppColors.primary),
                            ),
                            child: Text('Cancel'.tr()),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text('Add Beneficiary'.tr()),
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
}