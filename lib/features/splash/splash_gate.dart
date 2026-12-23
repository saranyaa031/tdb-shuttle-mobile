import 'package:flutter/material.dart';

import '../../core/motion/app_motion.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/generated/app_localizations.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _visible = true;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    if (!widget.enabled) {
      _visible = false;
      _gone = true;
      return;
    }
    Future<void>.delayed(AppMotion.splashHold, () {
      if (mounted) {
        setState(() => _visible = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_gone) {
      return widget.child;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          ignoring: !_visible,
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: AppMotion.reduce(context)
                ? Duration.zero
                : AppMotion.splashFade,
            onEnd: () {
              if (!_visible && mounted) {
                setState(() => _gone = true);
              }
            },
            child: const _SplashView(),
          ),
        ),
      ],
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return ColoredBox(
      color: AppColors.forest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleIn(
              child: Image.asset(
                'assets/branding/splash_logo.png',
                width: 148,
                height: 148,
                filterQuality: FilterQuality.high,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.appTitle ?? 'TDB Shuttle',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n?.brandSubtitle ?? 'Nilakkal · Pamba · Erumeli',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: AppColors.darkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
