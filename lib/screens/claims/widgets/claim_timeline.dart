import 'package:flutter/material.dart';
import '../../../models/claims_models.dart';
import '../../../config/theme.dart';
class ClaimTimeline extends StatelessWidget {
  final List<ClaimTrackingDetail> trackingDetails;
  const ClaimTimeline({super.key, required this.trackingDetails});
  @override
  Widget build(BuildContext context) {
    if (trackingDetails.isEmpty) {
      return Text(
        'No tracking information available',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
      );
    }
    return Column(
      children: List.generate(trackingDetails.length, (index) {
        final detail = trackingDetails[index];
        final isLast = index == trackingDetails.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: AppColors.border,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (detail.status != null)
                      Text(
                        detail.status!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    if (detail.date != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        detail.date!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                    if (detail.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        detail.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}