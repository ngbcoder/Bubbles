import 'dart:ui';

/// Visual color pair for a bubble: base fill and top-left specular highlight.
class BubbleColorSpec {
  const BubbleColorSpec({
    required this.base,
    required this.highlight,
  });

  final Color base;
  final Color highlight;
}

/// Color palette and theme constants matching design.md.
abstract final class BubblePalette {
  static const Color appBackground = Color(0xFF0F172A); // Slate 900
  static const Color playfieldBackground = Color(0xFF1E293B); // Slate 800
  static const Color playfieldBorder = Color(0xFF334155); // Slate 700
  static const Color selectionBorder = Color(0xFFFFFFFF);

  static const List<BubbleColorSpec> colors = [
    BubbleColorSpec(base: Color(0xFFEF4444), highlight: Color(0xFFFCA5A5)), // Red
    BubbleColorSpec(base: Color(0xFF3B82F6), highlight: Color(0xFF93C5FD)), // Blue
    BubbleColorSpec(base: Color(0xFF22C55E), highlight: Color(0xFF86EFAC)), // Green
    BubbleColorSpec(base: Color(0xFFF59E0B), highlight: Color(0xFFFDE68A)), // Amber
    BubbleColorSpec(base: Color(0xFFA855F7), highlight: Color(0xFFE9D5FF)), // Purple
    BubbleColorSpec(base: Color(0xFF06B6D4), highlight: Color(0xFFA5F3FC)), // Cyan
  ];

  static BubbleColorSpec specFor(int colorIndex) => colors[colorIndex];
}
