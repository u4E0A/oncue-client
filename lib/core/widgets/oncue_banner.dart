import 'package:material_ui/material_ui.dart';

import '../theme/oncue_theme.dart';

enum OnCueBannerTone { info, brand, ready, warn, danger }

class OnCueBanner extends StatelessWidget {
  const OnCueBanner({
    super.key,
    required this.icon,
    this.message,
    this.child,
    this.tone = OnCueBannerTone.info,
    this.trailing,
    this.margin,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.borderRadius = OnCueTokens.radiusMd,
  }) : assert(
         message != null || child != null,
         'Either message or child must be provided.',
       );

  final IconData icon;
  final String? message;
  final Widget? child;
  final OnCueBannerTone tone;
  final Widget? trailing;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  ({Color fg, Color bg, Color border}) _resolveColors(OnCueColors c) {
    switch (tone) {
      case OnCueBannerTone.info:
        return (fg: c.confirm, bg: c.confirmSoft, border: c.confirmBorder);
      case OnCueBannerTone.brand:
        return (fg: c.brand, bg: c.brandSoft, border: c.brandBorder);
      case OnCueBannerTone.ready:
        return (fg: c.ready, bg: c.readySoft, border: c.readyBorder);
      case OnCueBannerTone.warn:
        return (fg: c.warn, bg: c.warnSoft, border: c.warnBorder);
      case OnCueBannerTone.danger:
        return (fg: c.danger, bg: c.dangerSoft, border: c.dangerBorder);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final colors = _resolveColors(c);
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: colors.fg),
          const SizedBox(width: 8),
          Expanded(
            child:
                child ??
                Text(
                  message!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: OnCueTextStyles.labelWeight,
                    color: colors.fg,
                  ),
                ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
