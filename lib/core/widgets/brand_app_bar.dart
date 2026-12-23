import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showMark = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showMark;

  @override
  Size get preferredSize => Size.fromHeight(subtitle == null ? 68 : 92);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.gold : theme.colorScheme.primary;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final showSubtitle = subtitle != null && textScale <= 1.3;
    final showBrandMark = showMark && textScale <= 1.3;

    return AppBar(
      automaticallyImplyLeading: canPop,
      toolbarHeight: preferredSize.height - 3,
      titleSpacing: canPop ? 0 : AppSpacing.md,
      title: Row(
        children: [
          if (showBrandMark) ...[
            const BrandMark(size: 36),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                if (showSubtitle)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? AppColors.darkMuted
                          : theme.colorScheme.onSurfaceVariant,
                      letterSpacing: 0.4,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: Container(
          height: 3,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.saffronDeep,
                AppColors.gold,
                AppColors.saffron,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF1C2C24) : AppColors.saffronSoft,
        border: Border.all(
          color: isDark ? AppColors.gold : AppColors.saffron,
          width: 1.2,
        ),
      ),
      child: Icon(
        Icons.temple_hindu,
        size: size * 0.52,
        color: isDark ? AppColors.gold : AppColors.saffronDeep,
      ),
    );
  }
}
