import 'package:flutter/widgets.dart';

import '../../../extensions/nano_context_extensions.dart';
import '../models/nano_responsive_flex_config.dart';

/// Internal adaptive flex widget that renders [children] as a [Row]
/// on desktop/tablet viewports and as a [Column] on mobile viewports.
class NanoResponsiveFlexLayout extends StatelessWidget {
  /// Creates a [NanoResponsiveFlexLayout].
  const NanoResponsiveFlexLayout({
    required this.children,
    this.config,
    this.mobileConfig,
    this.tabletConfig,
    this.desktopConfig,
    super.key,
  });

  /// The list of child widgets.
  final List<Widget> children;

  /// Base flex configuration applied across all viewports.
  final NanoResponsiveFlexConfig? config;

  /// Optional flex configuration overrides for mobile viewports.
  final NanoResponsiveFlexConfig? mobileConfig;

  /// Optional flex configuration overrides for tablet viewports.
  final NanoResponsiveFlexConfig? tabletConfig;

  /// Optional flex configuration overrides for desktop viewports.
  final NanoResponsiveFlexConfig? desktopConfig;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final isMobile = screen.isMobile;
    final isTablet = screen.isTablet;

    final baseConfig = NanoResponsiveFlexConfig.fallback.merge(config);

    final effectiveConfig = baseConfig.merge(
      isMobile
          ? mobileConfig
          : isTablet
          ? tabletConfig
          : desktopConfig,
    );

    final shouldReverse = effectiveConfig.reverse ?? false;
    final effectiveChildren = shouldReverse
        ? children.reversed.toList(growable: false)
        : children;

    final effectiveSpacing = effectiveConfig.spacing ?? 0.0;
    final spacedChildren = <Widget>[];
    if (effectiveSpacing <= 0 || effectiveChildren.isEmpty) {
      spacedChildren.addAll(effectiveChildren);
    } else {
      for (var i = 0; i < effectiveChildren.length; i++) {
        spacedChildren.add(effectiveChildren[i]);
        if (i < effectiveChildren.length - 1) {
          spacedChildren.add(
            isMobile
                ? SizedBox(height: effectiveSpacing)
                : SizedBox(width: effectiveSpacing),
          );
        }
      }
    }

    if (isMobile) {
      return Column(
        mainAxisAlignment: effectiveConfig.mainAxisAlignment ??
            MainAxisAlignment.start,
        mainAxisSize: effectiveConfig.mainAxisSize ?? MainAxisSize.max,
        crossAxisAlignment: effectiveConfig.crossAxisAlignment ??
            CrossAxisAlignment.center,
        textDirection: effectiveConfig.textDirection,
        verticalDirection: effectiveConfig.verticalDirection ??
            VerticalDirection.down,
        textBaseline: effectiveConfig.textBaseline,
        children: spacedChildren,
      );
    }

    return Row(
      mainAxisAlignment: effectiveConfig.mainAxisAlignment ??
          MainAxisAlignment.start,
      mainAxisSize: effectiveConfig.mainAxisSize ?? MainAxisSize.max,
      crossAxisAlignment: effectiveConfig.crossAxisAlignment ??
          CrossAxisAlignment.center,
      textDirection: effectiveConfig.textDirection,
      verticalDirection: effectiveConfig.verticalDirection ??
          VerticalDirection.down,
      textBaseline: effectiveConfig.textBaseline,
      children: spacedChildren,
    );
  }
}
