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
          'PRIORITY LEVEL',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                fontSize: 13,
              ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(5, (index) {
            final priority = index + 1;
            final isSelected = selectedPriority == priority;
            final color = AppTheme.priorityColor(priority);

            return SizedBox(
              width: (MediaQuery.sizeOf(context).width - 48) / 3.2,
              child: _PriorityTile(
                priority: priority,
                color: color,
                isSelected: isSelected,
                onTap: () => onChanged(priority),
                label: _shortLabel(priority),
              ),
            );
          }),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 150),
          child: errorText != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline,
                          size: 14, color: Theme.of(context).colorScheme.error),
                      const SizedBox(width: 4),
                      Text(
                        errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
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

class _PriorityTile extends StatefulWidget {
  const _PriorityTile({
    required this.priority,
    required this.color,
    required this.isSelected,
    required this.onTap,
    required this.label,
  });

  final int priority;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  final String label;

  @override
  State<_PriorityTile> createState() => _PriorityTileState();
}

class _PriorityTileState extends State<_PriorityTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.isSelected;
    final color = widget.color;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : AppColors.borderMuted,
              width: isSelected ? 2 : 1.4,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'P${widget.priority}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
