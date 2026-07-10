import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    super.key,
    required this.selectedPriority,
    required this.onChanged,
    this.errorText,
  });

  final int? selectedPriority;
  final ValueChanged<int> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority Level',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(5, (index) {
            final priority = index + 1;
            final isSelected = selectedPriority == priority;
            final color = AppTheme.priorityColor(priority);
            final isCritical = priority <= 2;

            return SizedBox(
              width: (MediaQuery.sizeOf(context).width - 48) / 3.2,
              child: Material(
                color: isSelected
                    ? color.withValues(alpha: isCritical ? 0.35 : 0.25)
                    : AppTheme.priorityBackground(priority),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => onChanged(priority),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? color
                            : (isCritical
                                ? color.withValues(alpha: 0.6)
                                : Colors.transparent),
                        width: isSelected ? 2.5 : 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'P$priority',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? color : Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _shortLabel(priority),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isCritical ? FontWeight.w700 : FontWeight.w500,
                            color: isCritical ? color : Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            errorText!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  String _shortLabel(int priority) {
    switch (priority) {
      case 1:
        return 'CRITICAL';
      case 2:
        return 'URGENT';
      case 3:
        return 'MODERATE';
      case 4:
        return 'LOW';
      default:
        return 'MINOR';
    }
  }
}
