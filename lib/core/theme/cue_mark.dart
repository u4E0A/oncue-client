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
    final scale = size.width / 64.0;
    canvas.save();
    canvas.scale(scale, scale);

    const bgRect = Rect.fromLTWH(0, 0, 64, 64);
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1E293B), Color(0xFF0F172A), Color(0xFF090F1D)],
        stops: [0.0, 0.52, 1.0],
      ).createShader(bgRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect, const Radius.circular(16)),
      bgPaint,
    );

    const rimRect = Rect.fromLTWH(0.75, 0.75, 62.5, 62.5);
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x29FFFFFF), Color(0x08FFFFFF)],
      ).createShader(bgRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rimRect, const Radius.circular(15.25)),
      rimPaint,
    );

    const topBarRect = Rect.fromLTWH(13, 18.5, 21, 7);
    final topBarPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
      ).createShader(topBarRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(topBarRect, const Radius.circular(3.5)),
      topBarPaint,
    );

    final haloPaint = Paint()..color = const Color(0x2E22D3EE);
    canvas.drawCircle(const Offset(45, 22), 10.5, haloPaint);

    const dotRect = Rect.fromLTWH(38.5, 15.5, 13, 13);
    final dotPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF38BDF8), Color(0xFF06B6D4), Color(0xFF0891B2)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(dotRect);
    canvas.drawCircle(const Offset(45, 22), 6.5, dotPaint);

    final tickPaint = Paint()..color = const Color(0x6138BDF8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(16.5, 28.5, 2.5, 7),
        const Radius.circular(1.25),
      ),
      tickPaint,
    );

    const botBarRect = Rect.fromLTWH(13, 38.5, 27, 7);
    final botBarPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFCBD5E1), Color(0xFF94A3B8)],
      ).createShader(botBarRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(botBarRect, const Radius.circular(3.5)),
      botBarPaint,
    );

    final pillPaint = Paint()..color = const Color(0x7322D3EE);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 38.5, 7.5, 7),
        const Radius.circular(3.5),
      ),
      pillPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
