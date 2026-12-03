import 'dart:ui';

import 'package:flutter/material.dart';

String fmt(Duration d) {
  final m = d.inMinutes;
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

Color hintColor(BuildContext c) =>
    Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.62);

/// Frosted panel: blur + translucent fill + 1px light border.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding,
    this.blur = 24,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final br = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Material(
          color: Colors.white.withValues(alpha: dark ? 0.08 : 0.55),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: br,
            side: BorderSide(
              color: borderColor ?? Colors.white.withValues(alpha: dark ? 0.14 : 0.75),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
          ),
        ),
      ),
    );
  }
}

/// Solid background with soft accent glows so glass has something to blur.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});
  final Widget child;

  Widget _glow(Color c, double a, double size) => IgnorePointer(
        child: SizedBox(
          width: size,
          height: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [c.withValues(alpha: a), c.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ColoredBox(
      color: cs.surface,
      child: Stack(
        children: [
          Positioned(top: -140, left: -100, child: _glow(cs.primary, 0.34, 460)),
          Positioned(bottom: -180, right: -120, child: _glow(cs.primary, 0.22, 560)),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
