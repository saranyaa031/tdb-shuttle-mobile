import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.forest : AppColors.cream;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: base),
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: isDark ? 0.34 : 0.22,
              child: Image.asset(
                'assets/branding/ayyappa_backdrop.jpg',
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.2),
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
        ColoredBox(color: base.withValues(alpha: isDark ? 0.58 : 0.68)),
        child,
      ],
    );
  }
}
