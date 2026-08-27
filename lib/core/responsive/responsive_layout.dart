import 'package:flutter/widgets.dart';

abstract final class AppBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
}

extension ResponsiveContext on BuildContext {
  double get viewportWidth => MediaQuery.sizeOf(this).width;
  bool get isTablet => viewportWidth >= AppBreakpoints.tablet;
  bool get isDesktop => viewportWidth >= AppBreakpoints.desktop;

  double get pagePadding {
    if (isDesktop) return 48;
    if (isTablet) return 32;
    return 20;
  }
}
