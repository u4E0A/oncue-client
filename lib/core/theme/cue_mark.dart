import 'package:material_ui/material_ui.dart';

/// Vector brand mark matching `oncue-core/core/clients/web/src/components/CueMark.tsx`.
class CueMark extends StatelessWidget {
  const CueMark({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CueMarkPainter(),
        child: Semantics(label: 'OnCue'),
      ),
    );
  }
}

class _CueMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    final bgPaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 24, 24),
        const Radius.circular(6),
      ),
      bgPaint,
    );

    final topBarPaint = Paint()..color = const Color(0xFFE2E8F0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5.5, 7.5, 7, 2),
        const Radius.circular(1),
      ),
      topBarPaint,
    );

    final bottomBarPaint = Paint()..color = const Color(0xFF94A3B8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5.5, 14.5, 9.5, 2),
        const Radius.circular(1),
      ),
      bottomBarPaint,
    );

    final dotPaint = Paint()..color = const Color(0xFF06B6D4);
    canvas.drawCircle(const Offset(16.5, 8.5), 2.6, dotPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
