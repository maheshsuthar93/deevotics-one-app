import 'package:flutter/material.dart';

import 'package:deevotics_one/core/enums/enums.dart';

abstract class ResponsiveHelper {
  static DialogThemeData dialogTheme(
    BuildContext context,
    DialogThemeData base,
  ) {
    if (getScreenType(context) != ScreenType.mobile) return base;
    final insets = dialogInsets(context);
    final width = MediaQuery.sizeOf(context).width;
    return base.copyWith(
      insetPadding: insets,
      constraints: width < 600
          ? BoxConstraints(
              minWidth: (width - insets.horizontal).clamp(0.0, width),
            )
          : base.constraints,
    );
  }

  static EdgeInsets dialogInsets(
    BuildContext context, {
    EdgeInsets fallback = const EdgeInsets.symmetric(
      horizontal: 40,
      vertical: 24,
    ),
  }) => getScreenType(context) == ScreenType.mobile
      ? fallback.copyWith(left: 12, right: 12)
      : fallback;

  static ScreenType getScreenType(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    // Desktop
    if (size.width >= 1200) {
      return ScreenType.desktop;
    }

    // Tablet
    if (size.shortestSide >= 600) {
      return ScreenType.tablet;
    }

    return ScreenType.mobile;
  }

  static double determineDialogHeight(ScreenType screenType) {
    switch (screenType) {
      case ScreenType.mobile:
        return 700.0;
      case ScreenType.tablet:
        return 550.0;
      case ScreenType.desktop:
        return 600.0;
    }
  }
}
