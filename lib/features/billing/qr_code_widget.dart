import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';

/// Parsed SVG QR payload from `/api/v1/billing/checkout`
/// (`data:image/svg+xml;base64,...` containing `<path d="M...h...v...z">`).
class ParsedSvgQrMatrix {
  const ParsedSvgQrMatrix({required this.viewBoxSize, required this.rects});

  final double viewBoxSize;
  final List<Rect> rects;

  static ParsedSvgQrMatrix? tryParseDataUri(String? qrCodeUrl) {
    if (qrCodeUrl == null) return null;
    const prefix = 'data:image/svg+xml;base64,';
    if (!qrCodeUrl.startsWith(prefix)) return null;
    try {
      final rawB64 = qrCodeUrl.substring(prefix.length).trim();
      final svg = utf8.decode(base64Decode(rawB64));
      final vbMatch = RegExp(
        r'viewBox="0\s+0\s+(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)"',
      ).firstMatch(svg);
      final pathMatch = RegExp(r'<path[^>]*\bd="([^"]+)"').firstMatch(svg);
      if (vbMatch == null || pathMatch == null) return null;

      final viewBoxSize = double.tryParse(vbMatch.group(1)!) ?? 0;
      if (viewBoxSize <= 0) return null;

      final pathData = pathMatch.group(1)!;
      final cmdRegex = RegExp(
        r'M(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)h(\d+(?:\.\d+)?)v(\d+(?:\.\d+)?)',
      );
      final rects = <Rect>[];
      for (final m in cmdRegex.allMatches(pathData)) {
        final x = double.parse(m.group(1)!);
        final y = double.parse(m.group(2)!);
        final w = double.parse(m.group(3)!);
        final h = double.parse(m.group(4)!);
        rects.add(Rect.fromLTWH(x, y, w, h));
      }
      if (rects.isEmpty) return null;
      return ParsedSvgQrMatrix(viewBoxSize: viewBoxSize, rects: rects);
    } catch (_) {
      return null;
    }
  }
}

class QrCodeDisplay extends StatefulWidget {
  const QrCodeDisplay({
    super.key,
    this.qrCodeUrl,
    required this.rawPayloadUrl,
    this.expiresAt,
    this.size = 192,
  });

  final String? qrCodeUrl;
  final String rawPayloadUrl;
  final DateTime? expiresAt;
  final double size;

  @override
  State<QrCodeDisplay> createState() => _QrCodeDisplayState();
}

class _QrCodeDisplayState extends State<QrCodeDisplay> {
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  ParsedSvgQrMatrix? _parsedSvg;
  Uint8List? _pngBytes;

  @override
  void initState() {
    super.initState();
    _decodeQrPayload();
    _syncRemaining();
    if (widget.expiresAt != null) {
      _countdownTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _syncRemaining(),
      );
    }
  }

  @override
  void didUpdateWidget(covariant QrCodeDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.qrCodeUrl != widget.qrCodeUrl) {
      _decodeQrPayload();
    }
    if (oldWidget.expiresAt != widget.expiresAt) {
      _countdownTimer?.cancel();
      _syncRemaining();
      if (widget.expiresAt != null) {
        _countdownTimer = Timer.periodic(
          const Duration(seconds: 1),
          (_) => _syncRemaining(),
        );
      }
    }
  }

  void _decodeQrPayload() {
    _parsedSvg = ParsedSvgQrMatrix.tryParseDataUri(widget.qrCodeUrl);
    _pngBytes = _parsedSvg == null
        ? _tryDecodePngDataUri(widget.qrCodeUrl)
        : null;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _syncRemaining() {
    final exp = widget.expiresAt;
    if (exp == null) {
      if (mounted && _remaining != Duration.zero) {
        setState(() => _remaining = Duration.zero);
      }
      return;
    }
    final diff = exp.toUtc().difference(DateTime.now().toUtc());
    final next = diff.isNegative ? Duration.zero : diff;
    if (mounted) {
      setState(() => _remaining = next);
    }
    if (next == Duration.zero) {
      _countdownTimer?.cancel();
    }
  }

  String _formatCountdown(Duration d) {
    final mins = d.inMinutes.toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Uint8List? _tryDecodePngDataUri(String? url) {
    if (url == null) return null;
    const prefix = 'data:image/png;base64,';
    if (!url.startsWith(prefix)) return null;
    try {
      return base64Decode(url.substring(prefix.length).trim());
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final parsedSvg = _parsedSvg;
    final pngBytes = _pngBytes;
    final hasExpired = widget.expiresAt != null && _remaining == Duration.zero;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: widget.size,
          height: widget.size,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.hair),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (parsedSvg != null)
                CustomPaint(
                  key: const ValueKey('billing-qr-svg-canvas'),
                  size: Size.square(widget.size - 20),
                  painter: _SvgQrPainter(parsedSvg),
                )
              else if (pngBytes != null)
                Image.memory(pngBytes, fit: BoxFit.contain)
              else
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.qr_code_2,
                      size: 56,
                      color: Color(0xFF0F172A),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () {
                        if (widget.rawPayloadUrl.isNotEmpty) {
                          Clipboard.setData(
                            ClipboardData(text: widget.rawPayloadUrl),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy, size: 14),
                      label: Text(context.l10n.billingCopyCode),
                    ),
                  ],
                ),
              if (hasExpired)
                Container(
                  color: Colors.white.withValues(alpha: 0.88),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    context.l10n.billingQrExpiredOverlay,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.danger,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.expiresAt != null) ...[
          const SizedBox(height: 6),
          Text(
            hasExpired
                ? context.l10n.billingQrExpired
                : context.l10n.billingQrRemaining(
                    _formatCountdown(_remaining),
                  ),
            key: const ValueKey('billing-qr-countdown'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: hasExpired ? c.danger : c.inkMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class _SvgQrPainter extends CustomPainter {
  const _SvgQrPainter(this.matrix);

  final ParsedSvgQrMatrix matrix;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final fgPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..isAntiAlias = false;

    final scale = size.width / matrix.viewBoxSize;
    for (final r in matrix.rects) {
      canvas.drawRect(
        Rect.fromLTWH(
          r.left * scale,
          r.top * scale,
          r.width * scale,
          r.height * scale,
        ),
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SvgQrPainter oldDelegate) =>
      oldDelegate.matrix != matrix;
}
