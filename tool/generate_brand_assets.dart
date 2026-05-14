// Generates the QuotePro brand PNGs used by `flutter_launcher_icons` and
// `flutter_native_splash`.
//
// Run with:
//   dart run tool/generate_brand_assets.dart
//
// Outputs (overwritten on every run):
//   assets/brand/quotepro-icon.png            1024x1024 full-bleed launcher
//   assets/brand/quotepro-icon-foreground.png 1024x1024 adaptive-icon foreground
//   assets/brand/quotepro-splash.png           512x512 splash glyph (transparent)
//
// The geometry mirrors the canonical 32x32 SVG signature:
//   <path d="M4 4 H14 V8 H8 V24 H14 V28 H4 Z" fill="#D4FF3F"/>
//   <path d="M28 4 H18 V8 H24 V24 H18 V28 H28 Z" fill="#D4FF3F"/>
//   <rect x="14" y="14" width="4" height="4" fill="#D4FF3F"/>

import 'dart:io';

import 'package:image/image.dart' as img;

final _brandGreen = img.ColorRgba8(0xD4, 0xFF, 0x3F, 0xFF);
final _brandBlack = img.ColorRgba8(0x12, 0x11, 0x0F, 0xFF);
final _transparent = img.ColorRgba8(0, 0, 0, 0);

void main(List<String> args) {
  final outDir = Directory('assets/brand');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  _write('${outDir.path}/quotepro-icon.png', _buildLauncherIcon(1024));
  _write(
    '${outDir.path}/quotepro-icon-foreground.png',
    _buildAdaptiveForeground(1024),
  );
  _write('${outDir.path}/quotepro-splash.png', _buildSplashGlyph(512));

  stdout.writeln('Wrote 3 brand PNGs to ${outDir.path}/');
}

/// Full-bleed dark tile with the green brand mark covering ~70% of the canvas.
img.Image _buildLauncherIcon(int size) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  img.fill(canvas, color: _brandBlack);
  final glyphSize = (size * 0.70).round();
  _paintGlyph(canvas, glyphSize, fill: _brandGreen, cutout: _brandBlack);
  return canvas;
}

/// Transparent canvas with the green brand mark sized for the adaptive icon
/// safe zone (~60% of the canvas, leaving margin for circular crop).
img.Image _buildAdaptiveForeground(int size) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  final glyphSize = (size * 0.60).round();
  _paintGlyph(canvas, glyphSize, fill: _brandGreen, cutout: _transparent);
  return canvas;
}

/// Transparent canvas with the green brand mark filling ~80% of the canvas,
/// for the native splash screen glyph.
img.Image _buildSplashGlyph(int size) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  final glyphSize = (size * 0.80).round();
  _paintGlyph(canvas, glyphSize, fill: _brandGreen, cutout: _transparent);
  return canvas;
}

/// Paints the canonical brand mark (left bracket + right bracket + center dot)
/// centered inside [canvas] at [glyphSize] logical pixels.
///
/// [fill] paints the brackets and dot, [cutout] paints the inner negative
/// space inside each bracket so the bracket reads as an outline.
void _paintGlyph(
  img.Image canvas,
  int glyphSize, {
  required img.Color fill,
  required img.Color cutout,
}) {
  final scale = glyphSize / 32.0;
  final dx = ((canvas.width - glyphSize) / 2).round();
  final dy = ((canvas.height - glyphSize) / 2).round();

  _Rect rect(double x, double y, double w, double h) => _Rect(
        dx + (x * scale).round(),
        dy + (y * scale).round(),
        (w * scale).round(),
        (h * scale).round(),
      );

  // Left bracket: outer 10x24 column with a 6x16 inner cut-out.
  _fillRect(canvas, rect(4, 4, 10, 24), fill);
  _fillRect(canvas, rect(8, 8, 6, 16), cutout);

  // Right bracket (mirror image).
  _fillRect(canvas, rect(18, 4, 10, 24), fill);
  _fillRect(canvas, rect(18, 8, 6, 16), cutout);

  // Center dot: 4x4 square at (14, 14).
  _fillRect(canvas, rect(14, 14, 4, 4), fill);
}

/// Fills [r] inside [canvas] with [color], clipping to the canvas bounds.
void _fillRect(img.Image canvas, _Rect r, img.Color color) {
  final right = (r.x + r.width).clamp(0, canvas.width);
  final bottom = (r.y + r.height).clamp(0, canvas.height);
  for (int y = r.y; y < bottom; y++) {
    if (y < 0) continue;
    for (int x = r.x; x < right; x++) {
      if (x < 0) continue;
      canvas.setPixel(x, y, color);
    }
  }
}

void _write(String path, img.Image image) {
  final bytes = img.encodePng(image);
  File(path).writeAsBytesSync(bytes);
  stdout.writeln('  wrote $path (${image.width}x${image.height})');
}

class _Rect {
  const _Rect(this.x, this.y, this.width, this.height);
  final int x;
  final int y;
  final int width;
  final int height;
}
