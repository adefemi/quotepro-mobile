import 'package:flutter/material.dart';

import '../design/quotepro_design_tokens.dart';

/// The QuotePro brand mark — two square brackets framing a centered dot,
/// drawn on a dark rounded tile.
///
/// Drawn natively (no SVG asset / package) so it stays crisp at any size.
///
/// The glyph geometry mirrors the canonical 32x32 logo signature:
/// ```svg
/// <path d="M4 4 H14 V8 H8 V24 H14 V28 H4 Z" />  <!-- left bracket -->
/// <path d="M28 4 H18 V8 H24 V24 H18 V28 H28 Z" /> <!-- right bracket -->
/// <rect x="14" y="14" width="4" height="4" />     <!-- center dot -->
/// ```
class QuoteProLogoMark extends StatelessWidget {
  const QuoteProLogoMark({
    super.key,
    this.size = 32,
    this.color,
    this.background,
    this.borderRadius = 0,
  });

  /// Edge length of the rendered tile in logical pixels.
  final double size;

  /// Override the glyph (brackets + dot) color. Defaults to
  /// [QuoteProColors.primary].
  final Color? color;

  /// Override the tile color. Defaults to the canonical near-black brand
  /// tile (`#12110F`). Pass [Colors.transparent] for a tile-less glyph.
  final Color? background;

  /// Tile corner radius. Defaults to 0 (square corners).
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final brandColor = color ?? QuoteProColors.primary;
    final tileColor = background ?? const Color(0xFF12110F);
    final glyphSize = size * 0.7;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: size,
        height: size,
        color: tileColor,
        alignment: Alignment.center,
        child: SizedBox.square(
          dimension: glyphSize,
          child: CustomPaint(painter: _QuoteProLogoMarkPainter(brandColor)),
        ),
      ),
    );
  }
}

class _QuoteProLogoMarkPainter extends CustomPainter {
  _QuoteProLogoMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 32.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final leftBracket = Path()
      ..moveTo(4 * scale, 4 * scale)
      ..lineTo(14 * scale, 4 * scale)
      ..lineTo(14 * scale, 8 * scale)
      ..lineTo(8 * scale, 8 * scale)
      ..lineTo(8 * scale, 24 * scale)
      ..lineTo(14 * scale, 24 * scale)
      ..lineTo(14 * scale, 28 * scale)
      ..lineTo(4 * scale, 28 * scale)
      ..close();

    final rightBracket = Path()
      ..moveTo(28 * scale, 4 * scale)
      ..lineTo(18 * scale, 4 * scale)
      ..lineTo(18 * scale, 8 * scale)
      ..lineTo(24 * scale, 8 * scale)
      ..lineTo(24 * scale, 24 * scale)
      ..lineTo(18 * scale, 24 * scale)
      ..lineTo(18 * scale, 28 * scale)
      ..lineTo(28 * scale, 28 * scale)
      ..close();

    final centerDot = Rect.fromLTWH(
      14 * scale,
      14 * scale,
      4 * scale,
      4 * scale,
    );

    canvas.drawPath(leftBracket, paint);
    canvas.drawPath(rightBracket, paint);
    canvas.drawRect(centerDot, paint);
  }

  @override
  bool shouldRepaint(covariant _QuoteProLogoMarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
