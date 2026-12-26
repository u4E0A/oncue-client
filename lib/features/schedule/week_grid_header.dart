import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class WeekGridNavBar extends StatelessWidget {
  const WeekGridNavBar({
    super.key,
    required this.weekOffset,
    required this.rangeLabel,
    required this.isNarrow,
    required this.mobileSpan,
    required this.onPrevWeek,
    required this.onResetWeek,
    required this.onNextWeek,
    required this.onMobileSpanChanged,
  });

  final int weekOffset;
  final String rangeLabel;
  final bool isNarrow;
  final int mobileSpan;
  final VoidCallback onPrevWeek;
  final VoidCallback onResetWeek;
  final VoidCallback onNextWeek;
  final ValueChanged<int> onMobileSpanChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final isCurrentWeek = weekOffset == 0;
    final relativePrefix = switch (weekOffset) {
      0 => null,
      1 => l10n.dateRelativeNextWeek,
      -1 => l10n.dateRelativeLastWeek,
      > 1 => l10n.dateWeeksAhead(weekOffset),
      _ => l10n.dateWeeksAgo(weekOffset.abs()),
    };
    final displayRange = relativePrefix == null
        ? rangeLabel
        : '$relativePrefix · $rangeLabel';

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton(
              onPressed: isCurrentWeek ? null : onResetWeek,
              style: isCurrentWeek
                  ? null
                  : OutlinedButton.styleFrom(
                      foregroundColor: c.brand,
                      backgroundColor: c.brandSoft,
                      side: BorderSide(color: c.brandBorder),
                    ),
              child: Text(
                isCurrentWeek ? l10n.dateThisWeek : l10n.dateBackToThisWeek,
              ),
            ),
            const SizedBox(width: 6),
            IconButton.outlined(
              tooltip: l10n.datePrevWeek,
              onPressed: onPrevWeek,
              icon: const Icon(Icons.chevron_left, size: 18),
            ),
            const SizedBox(width: 4),
            IconButton.outlined(
              tooltip: l10n.dateNextWeek,
              onPressed: onNextWeek,
              icon: const Icon(Icons.chevron_right, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              displayRange,
              style: OnCueTextStyles.monoNum(
                TextStyle(fontSize: 12, color: c.inkMuted),
              ),
            ),
          ],
        ),
        if (isNarrow)
          SegmentedButton<int>(
            key: const ValueKey('week-mobile-span-switcher'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 1, label: Text(l10n.dateSpan1Day)),
              ButtonSegment(value: 3, label: Text(l10n.dateSpan3Day)),
              ButtonSegment(value: 7, label: Text(l10n.dateSpan7Day)),
            ],
            selected: {mobileSpan},
            onSelectionChanged: (sel) => onMobileSpanChanged(sel.first),
          ),
      ],
    );
  }
}

class WeekGridDayHeaderRow extends StatelessWidget {
  const WeekGridDayHeaderRow({
    super.key,
    required this.timeColWidth,
    required this.columnsTotalWidth,
    required this.dayColWidth,
    required this.visibleDays,
    required this.scrollController,
  });

  final double timeColWidth;
  final double columnsTotalWidth;
  final double dayColWidth;
  final List<WeekDayInfo> visibleDays;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      decoration: BoxDecoration(
        color: c.sidebar,
        border: Border(bottom: BorderSide(color: c.hair)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: timeColWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Text(
                context.l10n.dateTimeCol,
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 10, color: c.inkMuted),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: columnsTotalWidth,
                child: Row(
                  children: visibleDays.map((d) {
                    final compact =
                        dayColWidth <
                        108 * MediaQuery.textScalerOf(context).scale(12) / 12;
                    return Container(
                      width: dayColWidth,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: d.isToday
                            ? c.brandSoft.withValues(alpha: 0.7)
                            : null,
                        border: Border(left: BorderSide(color: c.hair)),
                      ),
                      child: compact
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${d.shortLabel}  ${d.dateObj.day}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: OnCueTextStyles.headingWeight,
                                  color: d.isToday ? c.brand : c.ink,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    d.shortLabel,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: OnCueTextStyles.headingWeight,
                                      color: d.isToday ? c.brand : c.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: d.isToday ? c.brand : null,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    d.dateLabel,
                                    style: OnCueTextStyles.monoNum(
                                      TextStyle(
                                        fontSize: 10,
                                        fontWeight: d.isToday
                                            ? OnCueTextStyles.emphasisWeight
                                            : FontWeight.w400,
                                        color: d.isToday
                                            ? Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary
                                            : c.inkMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
