import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/medmal_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../media_upload_widget.dart';

class MedmalReviewScreen extends StatelessWidget {
  const MedmalReviewScreen({Key? key}) : super(key: key);

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 3,
              child: Text(value ?? '-', style: TextStyle(color: Colors.grey[800])))
        ],
      ),
    );
  }

  String? _getDisplayValue(dynamic value) {
    if (value == null) return '-';
    return value.toString();
  }

  String _getDropdownValue(List items, String? code) {
    if (code == null || items.isEmpty) return '-';
    try {
      final item = items.firstWhere((i) => i.code == code, orElse: () => null);
      return item?.descEn ?? '-';
    } catch (e) {
      return '-';
    }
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
              title: const Text('Review & Confirm'),
              leading: IconButton(
                icon: Icon(RtlHelper.getRtlIcon(context, Icons.arrow_back_ios, Icons.arrow_forward_ios)),
                onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/medmal-insured-info'),
              ),
            ),
            body: SafeArea(
              bottom: true,
              child: details == null
                  ? const Center(child: Text('No details'))
                  : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Insured Information Section
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Insured Information',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                _infoRow('Name', details.insuredDetails?.nameEng),
                                _infoRow('Date of Birth', details.insuredDetails?.birthDateG),
                                _infoRow('Nationality', _getDropdownValue(
                                  medmalProvider.cchinationalities,
                                  medmalProvider.selectedNationalityCode,
                                )),
                                _infoRow('Building Number', _getDisplayValue(
                                  details.addressDetails?.buildingNumber,
                                )),
                                _infoRow('National Code (Additional Number)', _getDisplayValue(
                                  details.addressDetails?.additionalNumber,
                                )),
                                _infoRow('Street Name', medmalProvider.streetName),
                                _infoRow('District Name', medmalProvider.districtName),
                                _infoRow('Postal Code', _getDisplayValue(
                                  details.addressDetails?.postalCode,
                                )),
                                _infoRow('Address Type', medmalProvider.selectedAddressType),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Policy Information Section
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Policy Information',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                _infoRow('Limit of Liability', _getDropdownValue(
                                  medmalProvider.indemnityLevelMaster,
                                  medmalProvider.selectedIndemnityCode,
                                )),
                                _infoRow('Period', _getDropdownValue(
                                  medmalProvider.periodList,
                                  medmalProvider.selectedPeriod,
                                )),
                                _infoRow('Name of Hospital', _getDropdownValue(
                                  medmalProvider.hospitalMasters,
                                  medmalProvider.selectedHospitalCode,
                                )),
                                _infoRow('Profession', _getDropdownValue(
                                  medmalProvider.professionMaster,
                                  medmalProvider.selectedProfessionCode,
                                )),
                                _infoRow('Premium', premiumData != null
                                    ? 'SAR ${(premiumData.totalIncludingVat ?? 0.0).toStringAsFixed(2)}'
                                    : '-'),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Document Upload Section
                        _buildDocumentSection(context, medmalProvider),

                        const SizedBox(height: 32),

                        // Navigation Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => NavigationHelper.safePop(
                                  context,
                                  fallbackRoute: '/medmal-insured-info',
                                ),
                                child: const Text('Previous'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  context.go('/medmal-payment');
                                },
                                child: const Text('Next'),
                              ),
                            ),
                          ],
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

  Widget _buildDocumentSection(BuildContext context, MedmalProvider provider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Document Upload',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Please upload the required documents',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Qualifications / Certification
            MediaUploadWidget(
              label: 'Qualifications / Certification',
              onMediaSelected: (results) {
                provider.setQualificationsDocs(results);
              },
              maxImages: 5,
              maxPdfs: 2,
              allowImages: true,
              allowPdfs: true,
            ),
            const SizedBox(height: 20),

            // Medical Approved License Copy
            MediaUploadWidget(
              label: 'Medical Approved License Copy',
              onMediaSelected: (results) {
                provider.setLicenseDocs(results);
              },
              maxImages: 5,
              maxPdfs: 2,
              allowImages: true,
              allowPdfs: true,
            ),
            const SizedBox(height: 20),

            // Customer ID Copy
            MediaUploadWidget(
              label: 'Customer ID Copy',
              onMediaSelected: (results) {
                provider.setIdDocs(results);
              },
              maxImages: 5,
              maxPdfs: 2,
              allowImages: true,
              allowPdfs: true,
            ),
            const SizedBox(height: 20),

            // Proposal Form Copy
            MediaUploadWidget(
              label: 'Proposal Form Copy',
              onMediaSelected: (results) {
                provider.setProposalDocs(results);
              },
              maxImages: 5,
              maxPdfs: 2,
              allowImages: true,
              allowPdfs: true,
            ),
          ],
        ),
      ),
    );
  }
}


