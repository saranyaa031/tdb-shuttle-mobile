import 'package:flutter/material.dart';

/// Forest, gold, and saffron brand tokens on a 4/8px grid.
abstract final class AppColors {
  static const saffron = Color(0xFFB45309);
  static const saffronDeep = Color(0xFF9A3412);
  static const saffronBright = Color(0xFFF59E0B);
  static const saffronGold = Color(0xFFFBBF24);
  static const saffronSoft = Color(0xFFFFEDD5);
  static const saffronWash = Color(0xFFFFF7ED);
  static const cream = Color(0xFFFFFBF5);
  static const ink = Color(0xFF1C1917);
  static const inkMuted = Color(0xFF57534E);
  static const stone = Color(0xFFE7E5E4);
  static const hairline = Color(0x1A1C1917);
  static const forest = Color(0xFF0C1612);
  static const forestBar = Color(0xFF101C17);
  static const forestCard = Color(0xFF17261E);
  static const gold = Color(0xFFE8C36A);
  static const goldSoft = Color(0xFFF3D48A);
  static const darkSurface = Color(0xFF0C1612);
  static const darkCard = Color(0xFF17261E);
  static const darkInk = Color(0xFFF6F0E4);
  static const darkMuted = Color(0xFFC9BBA3);
  static const success = Color(0xFF166534);
  static const successSoft = Color(0xFFDCFCE7);
  static const danger = Color(0xFFB91C1C);
  static const dangerSoft = Color(0xFFFEE2E2);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadii {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

abstract final class AppIconSize {
  static const sm = 16.0;
  static const md = 20.0;
  static const lg = 24.0;
}

abstract final class AppShadows {
  static List<BoxShadow> card(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return [
      BoxShadow(
        color: dark ? const Color(0x66000000) : const Color(0x14000000),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
      BoxShadow(
        color: dark ? const Color(0x33000000) : const Color(0x0A9A3412),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
    ];
  }
}
