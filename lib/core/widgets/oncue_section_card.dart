import 'package:material_ui/material_ui.dart';

import '../theme/oncue_theme.dart';

class OnCueContentContainer extends StatelessWidget {
  const OnCueContentContainer({
    super.key,
    required this.child,
    this.maxWidth = OnCueTokens.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class OnCueSectionCard extends StatelessWidget {
  const OnCueSectionCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.padding = const EdgeInsets.all(OnCueTokens.spaceLg),
    this.headerSpacing = OnCueTokens.spaceMd,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final double headerSpacing;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final hasHeader =
        title != null ||
        subtitle != null ||
        leading != null ||
        trailing != null;
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasHeader) ...[
              Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 8)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          Text(title!, style: OnCueTextStyles.sectionTitle(c)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(subtitle!, style: OnCueTextStyles.bodyMuted(c)),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
              SizedBox(height: headerSpacing),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
