import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import '../../config/theme.dart';

class StepProgressIndicator extends StatefulWidget {
  final int currentStep;
  final int totalSteps;
  final List<String>? stepLabels;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? completedColor;
  final double? height;
  final bool showLabels;

  const StepProgressIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.stepLabels,
    this.activeColor,
    this.inactiveColor,
    this.completedColor,
    this.height,
    this.showLabels = true,
  });

  @override
  State<StepProgressIndicator> createState() => _StepProgressIndicatorState();
}

class _StepProgressIndicatorState extends State<StepProgressIndicator>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.currentStep / (widget.totalSteps - 1),
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void didUpdateWidget(StepProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentStep != widget.currentStep) {
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: widget.currentStep / (widget.totalSteps - 1),
      ).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
      );
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.activeColor ?? AppColors.primary;
    final inactiveColor = widget.inactiveColor ?? AppColors.border;
    final completedColor = widget.completedColor ?? AppColors.primary;
    final height = widget.height ?? 4.0;

    return Column(
      children: [
        Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height / 2),
            color: inactiveColor,
          ),
          child: AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _progressAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(height / 2),
                    color: completedColor,
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.showLabels && widget.stepLabels != null) ...[
          const SizedBox(height: 12),
          _buildStepLabels(activeColor, completedColor, inactiveColor),
        ],
      ],
    );
  }

  Widget _buildStepLabels(
    Color activeColor,
    Color completedColor,
    Color inactiveColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.totalSteps, (index) {
        final isActive = index == widget.currentStep;
        final isCompleted = index < widget.currentStep;
        final label = widget.stepLabels![index];

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      isCompleted
                          ? completedColor
                          : isActive
                          ? activeColor
                          : inactiveColor,
                  border:
                      isActive && !isCompleted
                          ? Border.all(color: activeColor, width: 2)
                          : null,
                ),
                child: Center(
                  child:
                      isCompleted
                          ? const Icon(
                            Ionicons.checkmark,
                            size: 16,
                            color: AppColors.background,
                          )
                          : Text(
                            '${index + 1}',
                            style: TextStyle(
                              color:
                                  isActive || isCompleted
                                      ? AppColors.background
                                      : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                    color:
                        isActive
                            ? activeColor
                            : isCompleted
                            ? completedColor
                            : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (index < widget.totalSteps - 1) const SizedBox(width: 8),
            ],
          ),
        );
      }),
    );
  }
}

class StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> stepTitles;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? completedColor;

  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.stepTitles,
    this.activeColor,
    this.inactiveColor,
    this.completedColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = this.activeColor ?? AppColors.primary;
    final inactiveColor = this.inactiveColor ?? AppColors.border;
    final completedColor = this.completedColor ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(totalSteps, (index) {
              final isActive = index == currentStep;
              final isCompleted = index < currentStep;
              final isLast = index == totalSteps - 1;

              return Expanded(
                child: Row(
                  children: [
                    _buildStepCircle(
                      index,
                      isActive,
                      isCompleted,
                      activeColor,
                      completedColor,
                      inactiveColor,
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: isCompleted ? completedColor : inactiveColor,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:
                stepTitles.asMap().entries.map((entry) {
                  final index = entry.key;
                  final title = entry.value;
                  final isActive = index == currentStep;
                  final isCompleted = index < currentStep;

                  return Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.normal,
                        color:
                            isActive
                                ? activeColor
                                : isCompleted
                                ? completedColor
                                : AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCircle(
    int index,
    bool isActive,
    bool isCompleted,
    Color activeColor,
    Color completedColor,
    Color inactiveColor,
  ) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            isCompleted
                ? completedColor
                : isActive
                ? activeColor
                : inactiveColor,
        border:
            isActive && !isCompleted
                ? Border.all(color: activeColor, width: 2)
                : null,
      ),
      child: Center(
        child:
            isCompleted
                ? const Icon(Ionicons.checkmark, size: 18, color: AppColors.background)
                : Text(
                  '${index + 1}',
                  style: TextStyle(
                    color:
                        isActive || isCompleted
                            ? AppColors.background
                            : AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
      ),
    );
  }
}







