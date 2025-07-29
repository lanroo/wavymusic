import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class WavyAppBarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showBadge;
  final Color? backgroundColor;
  final Color? iconColor;

  const WavyAppBarButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.showBadge = false,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.primary.withAlpha((0.05 * 255).round()),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              color: iconColor ?? AppColors.text,
              size: 18,
            ),
            if (showBadge)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
} 