import 'package:flutter/material.dart';
import '../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
class MotorProgressIndicator extends StatelessWidget {
  final int currentStep;
  const MotorProgressIndicator({
    super.key,
    required this.currentStep,
  }) : assert(currentStep >= 1 && currentStep <= 3);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: _buildProgressStep(
              context,
              step: 1,
              title: 'Registration'.tr(),
              isActive: currentStep >= 1,
              isCompleted: currentStep > 1,
            ),
          ),
          Container(
            width: 40,
            height: 2,
            color: currentStep > 1 ? AppColors.primary : AppColors.border,
          ),
          Expanded(
            child: _buildProgressStep(
              context,
              step: 2,
              title: 'Risk Details'.tr(),
              isActive: currentStep >= 2,
              isCompleted: currentStep > 2,
            ),
          ),
          Container(
            width: 40,
            height: 2,
            color: currentStep > 2 ? AppColors.primary : AppColors.border,
          ),
          Expanded(
            child: _buildProgressStep(
              context,
              step: 3,
              title: 'Quotation'.tr(),
              isActive: currentStep >= 3,
              isCompleted: false,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildProgressStep(
    BuildContext context, {
    required int step,
    required String title,
    required bool isActive,
    required bool isCompleted,
  }) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.primary : AppColors.border,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(
                    Icons.check,
                    color: AppColors.background,
                    size: 20,
                  )
                : Text(
                    '$step',
                    style: TextStyle(
                      color: isActive
                          ? AppColors.background
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isActive
                    ? AppColors.primary
                    : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}