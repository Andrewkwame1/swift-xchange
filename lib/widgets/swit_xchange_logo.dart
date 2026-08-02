import 'package:flutter/material.dart';

/// A custom vector icon widget representing the SwitXchange brand.
///
/// Draws two interlocking currency exchange arcs forming a stylized 'S' shape.
///
/// UNUSED: nothing in lib/ imports this widget. The screens draw their headers
/// with Material icons instead. Keep it if the brand mark is going into the
/// app bars, otherwise delete it — an unused widget still has to be maintained
/// through every theme change.
class SwitXchangeLogo extends StatelessWidget {
  final double size;
  final bool showBackground;
  final Color? backgroundColor;
  final Color? primaryAccent;
  final Color? secondaryAccent;

  const SwitXchangeLogo({
    super.key,
    this.size = 40.0,
    this.showBackground = true,
    this.backgroundColor,
    this.primaryAccent,
    this.secondaryAccent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Note this widget resolves its own colours instead of using
    // AppColors.of(context), because every parameter is overridable — it has
    // to render correctly on surfaces outside the standard palette too.
    //
    // The background stays dark in BOTH themes by design: the mark is a badge
    // rather than a text glyph, and inverting it made it vanish on the light
    // scaffold.
    final bg = backgroundColor ??
        (isDark ? const Color(0xFF2A3B47) : const Color(0xFF1E2B36));
    final primary = primaryAccent ??
        (isDark ? const Color(0xFF10B981) : const Color(0xFF2E6B45));
    final secondary = secondaryAccent ?? const Color(0xFFEAF3EC);

    return Container(
      width: size,
      height: size,
      decoration: showBackground
          ? BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(size * 0.28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            )
          : null,
      padding: showBackground ? EdgeInsets.all(size * 0.18) : EdgeInsets.zero,
      child: CustomPaint(
        size: Size(size, size),
        painter: _SwitXchangeLogoPainter(
          primaryColor: primary,
          secondaryColor: secondary,
        ),
      ),
    );
  }
}

class _SwitXchangeLogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;

  _SwitXchangeLogoPainter({
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.14;

    // Top arc (Emerald / Primary) -> curves right and down
    final primaryPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final primaryArrowPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    // Bottom arc (Mint / Secondary) -> curves left and up
    final secondaryPaint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final secondaryArrowPaint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Path 1: Top Curve (Left to Right, ending in downward arrow)
    final topPath = Path()
      ..moveTo(w * 0.2, h * 0.35)
      ..cubicTo(
        w * 0.2, h * 0.15,
        w * 0.8, h * 0.15,
        w * 0.8, h * 0.45,
      );
    canvas.drawPath(topPath, primaryPaint);

    // Arrowhead 1 on Top Curve
    final topArrow = Path()
      ..moveTo(w * 0.8, h * 0.52)
      ..lineTo(w * 0.68, h * 0.40)
      ..lineTo(w * 0.92, h * 0.40)
      ..close();
    canvas.drawPath(topArrow, primaryArrowPaint);

    // Path 2: Bottom Curve (Right to Left, ending in upward arrow)
    final bottomPath = Path()
      ..moveTo(w * 0.8, h * 0.65)
      ..cubicTo(
        w * 0.8, h * 0.85,
        w * 0.2, h * 0.85,
        w * 0.2, h * 0.55,
      );
    canvas.drawPath(bottomPath, secondaryPaint);

    // Arrowhead 2 on Bottom Curve
    final bottomArrow = Path()
      ..moveTo(w * 0.2, h * 0.48)
      ..lineTo(w * 0.08, h * 0.60)
      ..lineTo(w * 0.32, h * 0.60)
      ..close();
    canvas.drawPath(bottomArrow, secondaryArrowPaint);
  }

  @override
  bool shouldRepaint(covariant _SwitXchangeLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
