import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double? blur;
  final double? opacity;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BoxShadow? boxShadow;
  final bool isElevated;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 20,
    this.opacity = 0.25,
    this.backgroundColor,
    this.borderRadius,
    this.padding,
    this.margin,
    this.boxShadow,
    this.isElevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadiusValue = borderRadius ?? BorderRadius.circular(AppTheme.radiusLarge);
    final backgroundColorValue = backgroundColor ?? (theme.brightness == Brightness.light 
        ? Colors.white.withOpacity(opacity!)
        : const Color(0xFF1e293b).withOpacity(opacity!));

    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: borderRadiusValue,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blur!,
            sigmaY: blur!,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColorValue,
              borderRadius: borderRadiusValue,
              boxShadow: isElevated
                  ? [
                      if (boxShadow == null)
                        BoxShadow(
                          color: theme.brightness == Brightness.light
                              ? Colors.black.withOpacity(0.05)
                              : Colors.white.withOpacity(0.1),
                          offset: const Offset(0, 2),
                          blurRadius: 10,
                          spreadRadius: 0,
                        ),
                      if (boxShadow != null) boxShadow!,
                    ]
                  : null,
            ),
            child: Padding(
              padding: padding ?? const EdgeInsets.all(24),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class GlassCardHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double? titleSize;
  final double? subtitleSize;

  const GlassCardHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.titleSize,
    this.subtitleSize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleFontSize = titleSize ?? 18;
    final subtitleFontSize = subtitleSize ?? 14;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w700,
                      color: theme.brightness == Brightness.light
                          ? const Color(0xFF1e293b)
                          : Colors.white,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: GoogleFonts.manrope(
                        fontSize: subtitleFontSize,
                        fontWeight: FontWeight.w400,
                        color: theme.brightness == Brightness.light
                            ? const Color(0xFF475569)
                            : Colors.grey.shade300,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class GlassCardContent extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const GlassCardContent({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}

class GlassCardFooter extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment alignment;

  const GlassCardFooter({
    super.key,
    required this.children,
    this.alignment = MainAxisAlignment.spaceBetween,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      children: children,
    );
  }
}
