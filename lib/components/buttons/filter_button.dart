import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class FilterButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? activeColor;
  final bool showCheckmark;

  const FilterButton({
    super.key,
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
    this.activeColor,
    this.showCheckmark = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = activeColor ?? AppColors.primary;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isSelected
                ? LinearGradient(
                    colors: [
                      color.withAlpha(204), // 0.8 * 255
                      color,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
              color: isSelected 
                ? null 
                : isDark 
                  ? Colors.white.withAlpha(15)
                  : Colors.black.withAlpha(5),
              border: Border.all(
                color: isSelected 
                  ? color 
                  : isDark
                    ? Colors.white.withAlpha(30)
                    : Colors.black.withAlpha(20),
                width: 1.5,
              ),
              boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withAlpha(77), // 0.3 * 255
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 18,
                    color: isSelected
                      ? Colors.white
                      : isDark
                        ? Colors.white.withAlpha(230) // 0.9 * 255
                        : Colors.black.withAlpha(204), // 0.8 * 255
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                      ? Colors.white
                      : isDark
                        ? Colors.white.withAlpha(230) // 0.9 * 255
                        : Colors.black.withAlpha(204), // 0.8 * 255
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
                if (isSelected && showCheckmark) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: Colors.white.withAlpha(230), // 0.9 * 255
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
} 