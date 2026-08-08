import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Design system icon badge with liquid gradients, glass fill, and soft shadow.
class GlassIconBadge extends StatelessWidget {
  const GlassIconBadge({
    required this.icon,
    super.key,
    this.gradientColors,
    this.backgroundColor,
    this.iconColor = Colors.white,
    this.iconSize = 28.0,
    this.padding = 14.0,
    this.shape = BoxShape.circle,
    this.borderRadius = 16.0,
    this.hasShadow = true,
  });

  final IconData icon;
  final List<Color>? gradientColors;
  final Color? backgroundColor;
  final Color iconColor;
  final double iconSize;
  final double padding;
  final BoxShape shape;
  final double borderRadius;
  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = gradientColors != null
        ? LinearGradient(
            colors: gradientColors!,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : null;

    final effectiveBgColor = backgroundColor ??
        (gradientColors == null
            ? AppColors.primary.withValues(alpha: 0.15)
            : null);

    final shadowColor = gradientColors != null && gradientColors!.isNotEmpty
        ? gradientColors!.first.withValues(alpha: 0.20)
        : AppColors.primary.withValues(alpha: 0.15);

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? BorderRadius.circular(borderRadius)
            : null,
        color: effectiveBgColor,
        gradient: effectiveGradient,
        boxShadow: hasShadow
            ? [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor,
      ),
    );
  }
}
