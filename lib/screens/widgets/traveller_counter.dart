import 'package:flutter/material.dart';
import '../../config/theme.dart';

class TravellerCounter extends StatelessWidget {
  final String title;
  final String ageRange;
  final int count;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final int? maxCount;

  const TravellerCounter({
    super.key,
    required this.title,
    required this.ageRange,
    required this.count,
    required this.onDecrement,
    required this.onIncrement,
    this.maxCount,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ageRange,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: count > 0 ? onDecrement : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: count > 0 ? AppColors.primary : AppColors.textSecondary,
              ),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text(
                  count.toString(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: (maxCount == null || count < maxCount!) ? onIncrement : null,
                icon: const Icon(Icons.add_circle_outline),
                color: (maxCount == null || count < maxCount!) 
                    ? AppColors.primary 
                    : AppColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}


