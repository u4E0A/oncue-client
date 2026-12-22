import 'package:material_ui/material_ui.dart';

class HardLockStripeOverlay extends StatelessWidget {
  const HardLockStripeOverlay({
    super.key,
    required this.stripeColor,
    this.borderRadius = 0,
    this.spacing = 10,
    this.strokeWidth = 2,
    this.child,
  });

  final Color stripeColor;
  final double borderRadius;
  final double spacing;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final painted = CustomPaint(
      painter: _HardLockStripePainter(
        color: stripeColor,
        spacing: spacing,
        strokeWidth: strokeWidth,
      ),
      child: child,
    );
    if (borderRadius <= 0) return painted;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: painted,
    );
  }
}

class _HardLockStripePainter extends CustomPainter {
  const _HardLockStripePainter({
    required this.color,
    required this.spacing,
    required this.strokeWidth,
  });

  final Color color;
  final double spacing;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final limit = size.width + size.height;
    for (double offset = -size.height; offset < limit; offset += spacing) {
      canvas.drawLine(
        Offset(offset, size.height),
        Offset(offset + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HardLockStripePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.spacing != spacing ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
