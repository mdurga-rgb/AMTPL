import 'package:flutter/material.dart';
import '../../../models/hero_slide_model.dart';
import '../../../config/theme.dart';
import '../../../lightweight_image_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class HeroSlideListItem extends StatelessWidget {
  final HeroSlideModel slide;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleActive;
  final bool isDragging;
  const HeroSlideListItem({
    super.key,
    required this.slide,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
    this.isDragging = false,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isDragging ? 8 : 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.drag_handle,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Container(
              width: 120,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.surfaceVariant,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: slide.imageUrl != null && slide.imageUrl!.isNotEmpty
                    ? LightweightImageWidget(
                        imagePath: slide.imageUrl!,
                        fit: BoxFit.cover,
                        errorWidget: Container(
                          color: AppColors.surfaceVariant,
                          child: const Icon(
                            Icons.broken_image,
                            size: 40,
                            color: AppColors.error,
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.surfaceVariant,
                        child: const Icon(
                          Icons.image,
                          size: 40,
                          color: AppColors.textSecondary,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          slide.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: slide.isActive
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.textSecondary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          slide.isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: slide.isActive
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    slide.subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (slide.aspectRatio != null) ...[
                        Icon(
                          Icons.aspect_ratio,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${slide.aspectRatio!.toStringAsFixed(2)}:1',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Icon(
                        Icons.timer,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${slide.displayDuration}s',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Order: ${slide.order}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    slide.isActive ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: onToggleActive,
                  tooltip: slide.isActive
                      ? 'Deactivate'.tr()
                      : 'Activate',
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: onEdit,
                  tooltip: 'Edit'.tr(),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: onDelete,
                  color: AppColors.error,
                  tooltip: 'Delete'.tr(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}