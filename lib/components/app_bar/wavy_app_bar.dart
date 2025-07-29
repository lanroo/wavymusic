import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class WavyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showDivider;
  final Color? backgroundColor;
  final double height;

  const WavyAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.showDivider = true,
    this.backgroundColor,
    this.height = 64,
  });

  @override
  Size get preferredSize => Size.fromHeight(height + (showDivider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.background,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: Row(
                children: [
                  // Leading (geralmente foto de perfil)
                  if (leading != null)
                    Container(
                      width: 64,
                      height: height,
                      padding: const EdgeInsets.all(16),
                      child: leading,
                    )
                  else if (Navigator.of(context).canPop())
                    _buildBackButton(context),
                  
                  // Título e subtítulo
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: AppColors.textLight,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  // Actions (botões à direita)
                  if (actions != null)
                    Container(
                      height: height,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions!,
                      ),
                    ),
                ],
              ),
            ),
            if (showDivider)
              Container(
                height: 1,
                color: AppColors.primary.withAlpha((0.05 * 255).round()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Container(
      width: 64,
      height: height,
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: const Icon(
          Icons.arrow_back_ios_new,
          color: AppColors.text,
          size: 20,
        ),
      ),
    );
  }
} 