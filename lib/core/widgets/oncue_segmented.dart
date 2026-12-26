import 'package:material_ui/material_ui.dart';

import '../theme/oncue_theme.dart';

enum OnCueSegmentedTone { surface, ink }

class OnCueSegmentedOption<T> {
  const OnCueSegmentedOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Web-aligned segmented control matching `CueSegmented.tsx` (`surface` tone)
/// and `WorkspaceToolbar.tsx` (`ink` tone).
class OnCueSegmented<T> extends StatelessWidget {
  const OnCueSegmented({
    super.key,
    required this.value,
    required this.onChanged,
    required this.options,
    this.tone = OnCueSegmentedTone.surface,
    this.expand = false,
    this.compact = false,
    this.enabled = true,
  });

  final T value;
  final ValueChanged<T> onChanged;
  final List<OnCueSegmentedOption<T>> options;
  final OnCueSegmentedTone tone;
  final bool expand;
  final bool compact;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInk = tone == OnCueSegmentedTone.ink;
    final outerRadius = isInk ? 10.0 : 8.0;
    final innerRadius = isInk ? 7.0 : 6.0;
    final activeBg = isInk ? (isDark ? c.brand : c.ink) : c.surface;
    final activeFg = isInk ? (isDark ? c.canvas : c.surface) : c.ink;
    final inactiveFg = isInk ? c.inkSec : c.inkMuted;
    final fontSize = compact ? 11.0 : 12.0;
    final itemPadding = compact
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 5)
        : const EdgeInsets.symmetric(horizontal: 11, vertical: 6);

    Widget buildItem(OnCueSegmentedOption<T> opt) {
      final selected = opt.value == value;
      final item = Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        child: InkWell(
          borderRadius: BorderRadius.circular(innerRadius),
          onTap: enabled && !selected ? () => onChanged(opt.value) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            padding: itemPadding,
            decoration: BoxDecoration(
              color: selected ? activeBg : Colors.transparent,
              borderRadius: BorderRadius.circular(innerRadius),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (opt.icon != null) ...[
                  Icon(
                    opt.icon,
                    size: compact ? 13 : 14,
                    color: selected ? activeFg : inactiveFg,
                  ),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    opt.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: selected
                          ? OnCueTextStyles.emphasisWeight
                          : OnCueTextStyles.labelWeight,
                      color: enabled
                          ? (selected ? activeFg : inactiveFg)
                          : c.inkMuted.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return expand ? Expanded(child: item) : item;
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.sidebar,
        borderRadius: BorderRadius.circular(outerRadius),
        border: Border.all(color: c.hair),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              buildItem(options[i]),
            ],
          ],
        ),
      ),
    );
  }
}
