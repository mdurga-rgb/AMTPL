import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/medmal_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/image_compression_utils.dart';
import '../widgets/language_toggle_button.dart';
import '../media_upload_widget.dart';
import '../models/medmal_quote_request.dart';
import '../core/services/medmal_service.dart';
import '../core/services/storage_service.dart';
import '../core/utils/app_logger.dart';
import '../core/utils/date_conversion_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class MedmalReviewScreen extends StatefulWidget {
  const MedmalReviewScreen({super.key});

  @override
  State<MedmalReviewScreen> createState() => _MedmalReviewScreenState();
}

class _MedmalReviewScreenState extends State<MedmalReviewScreen> {
  bool _isSaving = false;

  Future<void> _handleNext() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final medmalProvider = Provider.of<MedmalProvider>(
        context,
        listen: false,
      );
      final details = medmalProvider.details;

      if (details == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Please complete all required information'.tr()),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final missingDocs = <String>[];
      if (medmalProvider.licenseDocs.isEmpty) {
        missingDocs.add('Medical Approved Licensed Copy');
      }
      if (medmalProvider.idDocs.isEmpty) {
        missingDocs.add('Customer ID Copy');
      }

      if (missingDocs.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Please upload the following mandatory documents: ${missingDocs.join(', ')}',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final List<dynamic> medmalImages = [];

      Future<String?> convertToBase64(MediaUploadResult doc) async {
        bool dialogShown = false;
        try {
          Uint8List? bytes = doc.bytes;

          if (bytes == null && !kIsWeb) {
            final file = File(doc.path);
            if (await file.exists()) {
              bytes = await file.readAsBytes();
            } else {
              AppLogger.d(
                '⚠️ [MEDMAL_REVIEW] File does not exist: ${doc.path}',
              );
              return null;
            }
          }

          if (bytes == null || bytes.isEmpty) {
            AppLogger.d(
              '⚠️ [MEDMAL_REVIEW] No bytes available for file: ${doc.fileName}',
            );
            return null;
          }

          if (bytes.length > ImageCompressionUtils.maxSizeBytes && mounted) {
            ImageCompressionUtils.showProcessingDialog(context);
            dialogShown = true;
          }

          // Compress image before base64 encoding to reduce payload size
          final compressedBytes =
              await ImageCompressionUtils.compressImageForBase64(
                bytes!,
                fileName: doc.fileName,
              );

          return base64Encode(compressedBytes);
        } catch (e) {
          AppLogger.d('❌ [MEDMAL_REVIEW] Error converting to base64: $e');
          return null;
        } finally {
          // Hide dialog if it was shown
          if (dialogShown && mounted) {
            ImageCompressionUtils.hideProcessingDialog(context);
          }
        }
      }

      for (var doc in medmalProvider.qualificationsDocs) {
        final base64String = await convertToBase64(doc);
        if (base64String != null) {
          medmalImages.add({
            'ImageTitle'.tr(): 'certi',
            'ImageMedia': base64String,
          });
        }
      }

      for (var doc in medmalProvider.licenseDocs) {
        final base64String = await convertToBase64(doc);
        if (base64String != null) {
          medmalImages.add({
            'ImageTitle'.tr(): 'medmal'.tr(),
            'ImageMedia': base64String,
          });
        }
      }

      for (var doc in medmalProvider.idDocs) {
        final base64String = await convertToBase64(doc);
        if (base64String != null) {
          medmalImages.add({
            'ImageTitle'.tr(): 'id',
            'ImageMedia': base64String,
          });
        }
      }

      for (var doc in medmalProvider.proposalDocs) {
        final base64String = await convertToBase64(doc);
        if (base64String != null) {
          medmalImages.add({
            'ImageTitle'.tr(): 'Kyc'.tr(),
            'ImageMedia': base64String,
          });
        }
      }

      for (var doc in medmalProvider.noClaimDeclarationDocs) {
        final base64String = await convertToBase64(doc);
        if (base64String != null) {
          medmalImages.add({
            'ImageTitle': 'no_claim_declaration',
            'ImageMedia': base64String,
          });
        }
      }

      final request = MedmalQuoteRequest(
        productCode: '5014',
        proposalNo: details.insuredDetails?.proposalNo?.toString(),
        insuredIdNo: details.insuredDetails?.insuredIdNo,
        bankCode: medmalProvider.selectedBankCode,
        ibanNumber: medmalProvider.ibanNumber,
        preferCommLang: medmalProvider.selectedPrefCommLang,
        preferCommChannel: medmalProvider.selectedPrefCommChannel,
        isHigherPosition:
            medmalProvider.selectedPositionHeldId != null ? '1' : '0',
        higherPositionCode: medmalProvider.selectedPositionHeldId,
        licenseNo: medmalProvider.licenseNo,
        licenseExpiryDate: medmalProvider.licenseExpiryDate,
        medmalImages: medmalImages.isNotEmpty ? medmalImages : null,
        additionalCoversInfo:
            medmalProvider.selectedAdditionalCovers.isNotEmpty
                ? medmalProvider.selectedAdditionalCovers
                : null,
      );

      AppLogger.d('✅ [MEDMAL_REVIEW] Saving MedMal quote...');
      final response = await MedmalService.saveMedmalQuote(request: request);

      if (response.success && response.data != null) {
        String? quotationNo;

        if (response.data!['St'] != null) {
          final status = response.data!['St'] as Map<String, dynamic>?;
          final statusDesc = status?['StatusDesc']?.toString();
          if (statusDesc != null && statusDesc.isNotEmpty) {
            final regex = RegExp(r'\d+');
            final match = regex.firstMatch(statusDesc);
            if (match != null) {
              quotationNo = match.group(0);
              AppLogger.d(
                '✅ [MEDMAL_REVIEW] Extracted quotation number from StatusDesc: $quotationNo',
              );
            }
          }
        }

        if (quotationNo == null || quotationNo.isEmpty) {
          if (response.data!['quotationNo'] != null) {
            quotationNo = response.data!['quotationNo'].toString();
          } else if (response.data!['QuotationNo'.tr()] != null) {
            quotationNo = response.data!['QuotationNo'.tr()].toString();
          } else if (response.data!['quotationNumber'] != null) {
            quotationNo = response.data!['quotationNumber'].toString();
          } else if (response.data!['QuotationNumber'.tr()] != null) {
            quotationNo = response.data!['QuotationNumber'.tr()].toString();
          }
        }

        if (quotationNo != null && quotationNo.isNotEmpty) {
          medmalProvider.setQuotationNumber(quotationNo);
          AppLogger.d(
            '✅ [MEDMAL_REVIEW] Quote saved with quotation number: $quotationNo',
          );

          if (response.data!['Details'] != null) {
            final details = response.data!['Details'] as Map<String, dynamic>?;
            final totalAmount = details?['TotalAmount'];
            if (totalAmount != null) {
              final totalAmountValue = (totalAmount as num?)?.toDouble();
              if (totalAmountValue != null && totalAmountValue > 0.0) {
                try {
                  await StorageService.prefs.setDouble(
                    'medmal_quote_premium_$quotationNo',
                    totalAmountValue,
                  );
                  AppLogger.d(
                    '💰 [MEDMAL_REVIEW] Stored TotalAmount $totalAmountValue for MedMal quotation $quotationNo',
                  );
                } catch (e) {
                  AppLogger.d('⚠️ [MEDMAL_REVIEW] Failed to store premium: $e');
                }
              }
            }
          }

          if (mounted) {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final totalPremium =
                medmalProvider.premiumData?.totalIncludingVat ?? 0.0;
            final mobileNumber =
                medmalProvider.mobileNumber ??
                authProvider.currentUser?.mobileNo ??
                '';
            final emailId =
                medmalProvider.emailId ??
                authProvider.currentUser?.emailId ??
                '';

            AppLogger.d(
              '🔍 [MEDMAL_REVIEW] ========== NAVIGATING TO PAYMENT ==========',
            );
            AppLogger.d('🔍 [MEDMAL_REVIEW] Quotation Number: $quotationNo');
            AppLogger.d(
              '🔍 [MEDMAL_REVIEW] Premium Data Available: ${medmalProvider.premiumData != null}',
            );
            if (medmalProvider.premiumData != null) {
              AppLogger.d(
                '🔍 [MEDMAL_REVIEW] Total Excluding VAT: ${medmalProvider.premiumData!.totalExcludingVat}',
              );
              AppLogger.d(
                '🔍 [MEDMAL_REVIEW] VAT Amount: ${medmalProvider.premiumData!.vatAmount}',
              );
              AppLogger.d(
                '🔍 [MEDMAL_REVIEW] Total Including VAT: ${medmalProvider.premiumData!.totalIncludingVat}',
              );
            }
            AppLogger.d(
              '🔍 [MEDMAL_REVIEW] Total Premium (to payment): $totalPremium',
            );
            AppLogger.d('🔍 [MEDMAL_REVIEW] Mobile Number: $mobileNumber');
            AppLogger.d('🔍 [MEDMAL_REVIEW] Email: $emailId');
            AppLogger.d(
              '🔍 [MEDMAL_REVIEW] ============================================',
            );

            if (totalPremium <= 0) {
              AppLogger.d(
                '❌ [MEDMAL_REVIEW] WARNING: Total premium is zero or negative: $totalPremium',
              );
              AppLogger.d(
                '❌ [MEDMAL_REVIEW] This may cause "Invalid Quotation Premium" error',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Invalid premium amount. Please ensure the quotation premium is calculated correctly.'
                        .tr(),
                  ),
                  backgroundColor: Colors.orange,
                  duration: const Duration(seconds: 4),
                ),
              );
            }

            context.go(
              '/payment',
              extra: {
                'type': 'Quote',
                'lob': 'Medmal',
                'quotationNo': quotationNo,
                'amount': totalPremium,
                'mobileNumber': mobileNumber,
                'email': emailId,
              },
            );
          }
        } else {
          AppLogger.d(
            '⚠️ [MEDMAL_REVIEW] Quote saved but no quotation number in response',
          );
          AppLogger.d('⚠️ [MEDMAL_REVIEW] Response data: ${response.data}');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Quote saved but quotation number not available'.tr(),
                ),
                backgroundColor: Colors.orange,
              ),
            );

            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final totalPremium =
                medmalProvider.premiumData?.totalIncludingVat ?? 0.0;
            final mobileNumber =
                medmalProvider.mobileNumber ??
                authProvider.currentUser?.mobileNo ??
                '';
            final emailId =
                medmalProvider.emailId ??
                authProvider.currentUser?.emailId ??
                '';

            context.go(
              '/payment',
              extra: {
                'type': 'Quote',
                'lob': 'Medmal',
                'amount': totalPremium,
                'mobileNumber': mobileNumber,
                'email': emailId,
              },
            );
          }
        }
      } else {
        AppLogger.d(
          '❌ [MEDMAL_REVIEW] Failed to save quote: ${response.message}',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.message ?? 'Failed to save quote. Please try again.',
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.d('❌ [MEDMAL_REVIEW] Error saving quote: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: ${e.toString()}'.tr()),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  double _getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return 12.0;
    if (width < 600) return 16.0;
    if (width < 1024) return 20.0;
    return 24.0;
  }

  double _getResponsiveFontSize(
    BuildContext context, {
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return mobile;
    if (width < 1024) return tablet;
    return desktop;
  }

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  String? _getDisplayValue(dynamic value) {
    if (value == null) return '-';
    return value.toString();
  }

  String _getDropdownValue(List items, String? code) {
    if (code == null || items.isEmpty) return '-';
    try {
      final codeStr = code.toString().trim();

      final matchingItems =
          items.where((i) => i.code.toString().trim() == codeStr).toList();

      if (matchingItems.isNotEmpty) {
        final item = matchingItems.first;
        final languageProvider = Provider.of<LanguageProvider>(
          context,
          listen: false,
        );
        final isArabic = languageProvider.isArabic;
        return isArabic
            ? (item.descAr ?? item.descEn ?? item.desc ?? '-')
            : (item.descEn ?? item.descAr ?? item.desc ?? '-');
      } else {
        AppLogger.d(
          '⚠️ [REVIEW_SCREEN] Dropdown item not found for code: $codeStr in ${items.length} items',
        );

        if (items.isNotEmpty) {
          final sampleCodes = items
              .take(3)
              .map((i) => '${i.code}(${i.code.runtimeType})')
              .join(', ');
          AppLogger.d(
            '⚠️ [REVIEW_SCREEN] Sample codes from list: $sampleCodes',
          );
        }
        return '-';
      }
    } catch (e) {
      AppLogger.d(
        '⚠️ [REVIEW_SCREEN] Error finding dropdown value for code $code: $e',
      );
      return '-';
    }
  }

  String? _formatDateOfBirthFromDetails(dynamic insuredDetails) {
    if (insuredDetails == null) {
      return null;
    }

    final insuredIdNo = insuredDetails.insuredIdNo;
    final isHijriId =
        insuredIdNo != null && insuredIdNo.isNotEmpty && insuredIdNo[0] == '1';
    final isGregorianId =
        insuredIdNo != null && insuredIdNo.isNotEmpty && insuredIdNo[0] == '2';

    String? formattedDob;

    if (isHijriId) {
      if (insuredDetails.birthDateH != null &&
          insuredDetails.birthDateH!.isNotEmpty) {
        final hijriDate = insuredDetails.birthDateH!;
        if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
          formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
            hijriDate,
          );
        } else if (hijriDate.contains('/')) {
          formattedDob = hijriDate;
        } else {
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
        }
      } else if (insuredDetails.birthDateG != null &&
          insuredDetails.birthDateG!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
          insuredDetails.birthDateG!,
        );
        if (gregorianDate != null) {
          final hijriDate = DateConversionUtils.convertGregorianToHijri(
            gregorianDate,
          );
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
        }
      }
    } else if (isGregorianId) {
      if (insuredDetails.birthDateG != null &&
          insuredDetails.birthDateG!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
          insuredDetails.birthDateG!,
        );
        if (gregorianDate != null) {
          final day = gregorianDate.day.toString().padLeft(2, '0');
          final month = gregorianDate.month.toString().padLeft(2, '0');
          final year = gregorianDate.year.toString();
          formattedDob = '$day/$month/$year';
        }
      } else if (insuredDetails.birthDateH != null &&
          insuredDetails.birthDateH!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.convertHijriToGregorian(
          insuredDetails.birthDateH!,
        );
        if (gregorianDate != null) {
          final day = gregorianDate.day.toString().padLeft(2, '0');
          final month = gregorianDate.month.toString().padLeft(2, '0');
          final year = gregorianDate.year.toString();
          formattedDob = '$day/$month/$year';
        }
      }
    } else {
      if (insuredDetails.birthDateH != null &&
          insuredDetails.birthDateH!.isNotEmpty) {
        final hijriDate = insuredDetails.birthDateH!;
        if (hijriDate.contains('-') && hijriDate.split('-')[0].length == 4) {
          formattedDob = DateConversionUtils.formatHijriYYYYMMDDToDDMMYYYY(
            hijriDate,
          );
        } else if (hijriDate.contains('/')) {
          formattedDob = hijriDate;
        } else {
          formattedDob = DateConversionUtils.formatHijriForDisplay(hijriDate);
        }
      } else if (insuredDetails.birthDateG != null &&
          insuredDetails.birthDateG!.isNotEmpty) {
        final gregorianDate = DateConversionUtils.parseDateYYYYMMDD(
          insuredDetails.birthDateG!,
        );
        if (gregorianDate != null) {
          final day = gregorianDate.day.toString().padLeft(2, '0');
          final month = gregorianDate.month.toString().padLeft(2, '0');
          final year = gregorianDate.year.toString();
          formattedDob = '$day/$month/$year';
        }
      }
    }

    return formattedDob;
  }

  Widget _buildInfoField(
    BuildContext context,
    String label,
    String? value, {
    bool isHighlighted = false,
  }) {
    final isMobile = _isMobile(context);
    final fieldSpacing = isMobile ? 8.0 : 10.0;
    final labelFontSize = _getResponsiveFontSize(
      context,
      mobile: 13.0,
      tablet: 14.0,
      desktop: 15.0,
    );
    final valueFontSize = _getResponsiveFontSize(
      context,
      mobile: isHighlighted ? 16.0 : 14.0,
      tablet: isHighlighted ? 18.0 : 15.0,
      desktop: isHighlighted ? 20.0 : 16.0,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: fieldSpacing),
      child: Container(
        padding: EdgeInsets.all(isMobile ? 10.0 : 12.0),
        decoration: BoxDecoration(
          color:
              isHighlighted
                  ? AppColors.primary.withOpacity(0.1)
                  : AppColors.background.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
          border:
              isHighlighted
                  ? Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                    width: 1.5,
                  )
                  : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: labelFontSize,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                value ?? '-',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: valueFontSize,
                  fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w600,
                  color:
                      isHighlighted ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, AuthProvider, MedmalProvider>(
      builder: (ctx, languageProvider, authProvider, medmalProvider, _) {
        final details = medmalProvider.details;
        final premiumData = medmalProvider.premiumData;

        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            appBar: AppBar(
              title: Text('Review & Confirm'.tr()),
              leading: IconButton(
                icon: Icon(
                  RtlHelper.getRtlIcon(
                    context,
                    Icons.arrow_back_ios,
                    Icons.arrow_forward_ios,
                  ),
                ),
                onPressed:
                    () => NavigationHelper.safePop(
                      context,
                      fallbackRoute: '/medmal-insured-info',
                    ),
              ),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child:
                  details == null
                      ? Center(child: Text('No details'.tr()))
                      : Builder(
                        builder: (context) {
                          final padding = _getResponsivePadding(context);
                          final spacing =
                              MediaQuery.of(context).size.width < 600
                                  ? 12.0
                                  : 16.0;
                          final titleFontSize = _getResponsiveFontSize(
                            context,
                            mobile: 18.0,
                            tablet: 20.0,
                            desktop: 22.0,
                          );
                          final isMobile = _isMobile(context);

                          return SingleChildScrollView(
                            padding: EdgeInsets.all(padding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildInsuredInfoSection(
                                  context,
                                  details,
                                  medmalProvider,
                                  titleFontSize,
                                  isMobile,
                                  padding,
                                ),

                                SizedBox(height: spacing),

                                _buildPolicyInfoSection(
                                  context,
                                  medmalProvider,
                                  premiumData,
                                  titleFontSize,
                                  isMobile,
                                  padding,
                                ),

                                SizedBox(height: spacing),

                                _buildDocumentSection(context, medmalProvider),

                                SizedBox(height: spacing * 1.5),

                                _buildNavigationButtons(
                                  context,
                                  padding,
                                  isMobile,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInsuredInfoSection(
    BuildContext context,
    dynamic details,
    MedmalProvider medmalProvider,
    double titleFontSize,
    bool isMobile,
    double padding,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(isMobile ? 12.0 : 16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Insured Information',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: isMobile ? 12.0 : 16.0),

          _buildInfoField(
            context,
            'Insured Name',
            details.insuredDetails?.nameEng,
          ),
          _buildInfoField(
            context,
            'Date of Birth',
            _formatDateOfBirthFromDetails(details.insuredDetails),
          ),
          _buildInfoField(
            context,
            'Nationality',
            _getDropdownValue(
              medmalProvider.cchinationalities,
              medmalProvider.selectedNationalityCode,
            ),
          ),
          _buildInfoField(
            context,
            'Building Number',
            _getDisplayValue(details.addressDetails?.buildingNumber),
          ),
          _buildInfoField(
            context,
            'Additional Code',
            _getDisplayValue(details.addressDetails?.additionalNumber),
          ),
          _buildInfoField(context, 'Street Name', medmalProvider.streetName),
          _buildInfoField(
            context,
            'District Name',
            medmalProvider.districtName,
          ),
          _buildInfoField(
            context,
            'Postal Code',
            _getDisplayValue(details.addressDetails?.postalCode),
          ),
          _buildInfoField(context, 'License Number', medmalProvider.licenseNo),
          _buildInfoField(
            context,
            'License Expiry Date',
            medmalProvider.licenseExpiryDate,
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyInfoSection(
    BuildContext context,
    MedmalProvider medmalProvider,
    dynamic premiumData,
    double titleFontSize,
    bool isMobile,
    double padding,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(isMobile ? 12.0 : 16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Policy Information',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: isMobile ? 12.0 : 16.0),

          Builder(
            builder: (context) {
              AppLogger.d('🔍 [REVIEW_SCREEN] Policy Information Debug:');
              AppLogger.d(
                '  - Selected Indemnity Code: ${medmalProvider.selectedIndemnityCode}',
              );
              AppLogger.d(
                '  - Indemnity Items Count: ${medmalProvider.indemnityLevelMaster.length}',
              );
              AppLogger.d(
                '  - Selected Scheme Code: ${medmalProvider.selectedSchemeCode}',
              );
              AppLogger.d(
                '  - Scheme Items Count: ${medmalProvider.schemeMaster.length}',
              );
              AppLogger.d(
                '  - Selected Period: ${medmalProvider.selectedPeriod}',
              );
              AppLogger.d(
                '  - Period Items Count: ${medmalProvider.periodList.length}',
              );
              AppLogger.d(
                '  - Selected Hospital Code: ${medmalProvider.selectedHospitalCode}',
              );
              AppLogger.d(
                '  - Hospital Items Count: ${medmalProvider.hospitalMasters.length}',
              );
              AppLogger.d(
                '  - Selected Profession Code: ${medmalProvider.selectedProfessionCode}',
              );
              AppLogger.d(
                '  - Profession Items Count: ${medmalProvider.professionMaster.length}',
              );
              return const SizedBox.shrink();
            },
          ),
          _buildInfoField(
            context,
            'Limit of Liability',
            _getDropdownValue(
              medmalProvider.indemnityLevelMaster,
              medmalProvider.selectedIndemnityCode,
            ),
          ),
          _buildInfoField(
            context,
            'Period',
            _getDropdownValue(
              medmalProvider.periodList,
              medmalProvider.selectedPeriod,
            ),
          ),
          _buildInfoField(
            context,
            'Name of Hospital',
            _getDropdownValue(
              medmalProvider.hospitalMasters,
              medmalProvider.selectedHospitalCode,
            ),
          ),
          _buildInfoField(
            context,
            'Profession',
            _getDropdownValue(
              medmalProvider.professionMaster,
              medmalProvider.selectedProfessionCode,
            ),
          ),
          _buildInfoField(
            context,
            'Premium',
            premiumData != null
                ? '${(premiumData.totalIncludingVat ?? 0.0).toStringAsFixed(2)} SAR'
                : '-',
            isHighlighted: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentSection(BuildContext context, MedmalProvider provider) {
    final isMobile = _isMobile(context);
    final padding = _getResponsivePadding(context);
    final titleFontSize = _getResponsiveFontSize(
      context,
      mobile: 18.0,
      tablet: 20.0,
      desktop: 22.0,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(isMobile ? 12.0 : 16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Document Upload',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: isMobile ? 8.0 : 10.0),
          Text(
            'Please upload the required documents',
            style: TextStyle(
              fontSize: _getResponsiveFontSize(
                context,
                mobile: 13.0,
                tablet: 14.0,
                desktop: 15.0,
              ),
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: isMobile ? 16.0 : 20.0),

          MediaUploadWidget(
            label: 'Qualification/Certificates',
            uploadedMedia: provider.qualificationsDocs,
            onMediaSelected: (results) {
              provider.setQualificationsDocs(results);
            },
            maxImages: 1,
            maxPdfs: 1,
            allowImages: true,
            allowPdfs: true,
          ),
          SizedBox(height: isMobile ? 16.0 : 20.0),

          MediaUploadWidget(
            label: 'Medical Approved Licensed Copy'.tr(),
            uploadedMedia: provider.licenseDocs,
            onMediaSelected: (results) {
              provider.setLicenseDocs(results);
            },
            maxImages: 1,
            maxPdfs: 1,
            allowImages: true,
            allowPdfs: true,
          ),
          SizedBox(height: isMobile ? 16.0 : 20.0),

          MediaUploadWidget(
            label: 'Customer ID Copy'.tr(),
            uploadedMedia: provider.idDocs,
            onMediaSelected: (results) {
              provider.setIdDocs(results);
            },
            maxImages: 1,
            maxPdfs: 1,
            allowImages: true,
            allowPdfs: true,
          ),
          SizedBox(height: isMobile ? 16.0 : 20.0),

          MediaUploadWidget(
            label: 'No claim declaration'.tr(),
            uploadedMedia: provider.noClaimDeclarationDocs,
            onMediaSelected: (results) {
              provider.setNoClaimDeclarationDocs(results);
            },
            maxImages: 1,
            maxPdfs: 1,
            allowImages: true,
            allowPdfs: true,
          ),
          SizedBox(height: isMobile ? 16.0 : 20.0),

          MediaUploadWidget(
            label: 'Proposal Form Copy'.tr(),
            uploadedMedia: provider.proposalDocs,
            onMediaSelected: (results) {
              provider.setProposalDocs(results);
            },
            maxImages: 1,
            maxPdfs: 1,
            allowImages: true,
            allowPdfs: true,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(
    BuildContext context,
    double padding,
    bool isMobile,
  ) {
    final buttonPadding = isMobile ? 14.0 : 16.0;

    return Container(
      padding: EdgeInsets.only(
        left: padding,
        right: padding,
        top: padding,
        bottom: padding + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed:
                  () => NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/medmal-insured-info',
                  ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(vertical: buttonPadding),
                minimumSize: Size(0, 48),
              ),
              child: Text(
                'Previous',
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(
                    context,
                    mobile: 15.0,
                    tablet: 16.0,
                    desktop: 16.0,
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: isMobile ? 12.0 : 16.0),
          Expanded(
            child: ElevatedButton(
              onPressed: _isSaving ? null : _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(vertical: buttonPadding),
                minimumSize: Size(0, 48),
                elevation: 2,
              ),
              child:
                  _isSaving
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.background,
                          ),
                        ),
                      )
                      : Text(
                        'Next'.tr(),
                        style: TextStyle(
                          fontSize: _getResponsiveFontSize(
                            context,
                            mobile: 15.0,
                            tablet: 16.0,
                            desktop: 16.0,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
