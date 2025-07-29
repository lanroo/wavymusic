import 'package:flutter/material.dart';

class MenuButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? color;

  const MenuButton({super.key, this.onPressed, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton(
      icon: const Icon(Icons.menu),
      color: color ?? theme.iconTheme.color,
      onPressed: onPressed,
      tooltip: 'Menu',
    );
  }
} 