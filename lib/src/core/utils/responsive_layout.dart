import 'package:flutter/material.dart';

/// Responsive web & mobile layout breakpoints matching the reference design.
class ResponsiveLayout {
  ResponsiveLayout._();

  static const double mobileMax = 639;
  static const double tabletMax = 1023;
  static const double contentMaxWidth = 1280;

  static bool isMobile(double width) => width <= mobileMax;
  static bool isTablet(double width) => width > mobileMax && width <= tabletMax;
  static bool isDesktop(double width) => width > tabletMax;

  static int gridColumns(double width, {int desktop = 4, int tablet = 3, int mobile = 2}) {
    if (isDesktop(width)) return desktop;
    if (isTablet(width)) return tablet;
    return mobile;
  }

  static double horizontalPadding(double width) {
    if (isDesktop(width)) return 32;
    if (isTablet(width)) return 24;
    return 16;
  }
}

/// Centers content within [ResponsiveLayout.contentMaxWidth] with responsive side padding.
class PageContainer extends StatelessWidget {
  const PageContainer({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveLayout.contentMaxWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPad = ResponsiveLayout.horizontalPadding(screenWidth);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: hPad),
          child: child,
        ),
      ),
    );
  }
}
