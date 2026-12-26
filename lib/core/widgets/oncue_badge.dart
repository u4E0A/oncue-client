import 'package:material_ui/material_ui.dart';

import '../theme/oncue_theme.dart';

class OnCueBadge extends StatelessWidget {
  const OnCueBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.borderColor,
    this.icon,
    this.showDot = false,
    this.mono = false,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    this.borderRadius = OnCueTokens.radiusSm,
  });

  final String label;
  final Color color;
  final Color backgroundColor;
  final Color? borderColor;
  final IconData? icon;
  final bool showDot;
  final bool mono;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: OnCueTextStyles.emphasisWeight,
      color: color,
    );
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: mono ? OnCueTextStyles.monoNum(baseStyle) : baseStyle,
            ),
          ),
        ],
      ),
    );
  }
}
