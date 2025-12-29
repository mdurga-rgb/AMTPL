import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/policy_wording_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../config/theme.dart';
import '../../lightweight_image_widget.dart';
import '../widgets/language_toggle_button.dart';
import '../../models/policy_wording_item_model.dart';
class PolicyWordingScreen extends StatefulWidget {
  const PolicyWordingScreen({super.key});
  @override
  State<PolicyWordingScreen> createState() => _PolicyWordingScreenState();
}
class _PolicyWordingScreenState extends State<PolicyWordingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PolicyWordingProvider>(context, listen: false).loadItems();
    });
  }
  Future<void> _handleDownload(PolicyWordingItemModel item) async {
    if (item.url.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid URL'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    try {
      await UrlLauncherHelper.launchUrl(item.url);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening document...'.tr()),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening URL: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<
      LanguageProvider,
      ThemeProvider,
      PolicyWordingProvider
    >(
      builder: (
        context,
        languageProvider,
        themeProvider,
        itemsProvider,
        child,
      ) {
        final isArabic = languageProvider.locale.languageCode == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              foregroundColor: AppColors.textPrimary,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/dashboard',
                  );
                },
              ),
              title: Text('Policy Wording'.tr()),
              actions: const [LanguageToggleButton()],
            ),
            body:
                itemsProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : itemsProvider.error != null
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
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              itemsProvider.error!,
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              itemsProvider.clearError();
                              itemsProvider.loadItems();
                            },
                            child: Text('Retry'.tr()),
                          ),
                        ],
                      ),
                    )
                    : itemsProvider.items.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 64,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No policy wording documents available.'.tr(),
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                    : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.55,
                          ),
                      itemCount: itemsProvider.items.length,
                      itemBuilder: (context, index) {
                        final item = itemsProvider.items[index];
                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: Color(0xFFC8C8C8),
                              width: 1.0,
                            ),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (item.imageUrl != null &&
                                      item.imageUrl!.isNotEmpty)
                                    SizedBox(
                                      height: constraints.maxWidth,
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(12),
                                          topRight: Radius.circular(12),
                                        ),
                                        child: LightweightImageWidget(
                                          imagePath: item.imageUrl!,
                                          fit: BoxFit.contain,
                                          cacheWidth: 400,
                                          cacheHeight: 400,
                                          errorWidget: Container(
                                            color: AppColors.surfaceVariant,
                                            child: const Icon(
                                              Icons.image_not_supported,
                                              size: 32,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          height: 48,
                                          child: Text(
                                            item.title,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        SizedBox(
                                          height: 44,
                                          child: ElevatedButton.icon(
                                            onPressed:
                                                () => _handleDownload(item),
                                            icon: const Icon(
                                              Icons.download,
                                              size: 18,
                                            ),
                                            label: Text(
                                              item.buttonLabel.isNotEmpty
                                                  ? item.buttonLabel
                                                  : 'Download'.tr(),
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  themeProvider.primaryColor,
                                              foregroundColor: Colors.white,
                                              padding: EdgeInsets.zero,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        );
                      },
                    ),
          ),
        );
      },
    );
  }
}