import 'package:material_ui/material_ui.dart';

import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';

class WeekGridNavBar extends StatelessWidget {
  const WeekGridNavBar({
    super.key,
    required this.rangeLabel,
    required this.isNarrow,
    required this.mobileSpan,
    required this.onPrevWeek,
    required this.onResetWeek,
    required this.onNextWeek,
    required this.onMobileSpanChanged,
  });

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
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.outlined(
              tooltip: '上一周',
              onPressed: onPrevWeek,
              icon: const Icon(Icons.chevron_left, size: 18),
            ),
            const SizedBox(width: 6),
            OutlinedButton(onPressed: onResetWeek, child: const Text('本周')),
            const SizedBox(width: 6),
            IconButton.outlined(
              tooltip: '下一周',
              onPressed: onNextWeek,
              icon: const Icon(Icons.chevron_right, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              rangeLabel,
              style: OnCueTextStyles.monoNum(
                TextStyle(fontSize: 12, color: c.inkMuted),
              ),
            ),
          ],
        ),
        if (isNarrow)
          SegmentedButton<int>(
            key: const ValueKey('week-mobile-span-switcher'),
            segments: const [
              ButtonSegment(value: 1, label: Text('1日')),
              ButtonSegment(value: 3, label: Text('3日')),
              ButtonSegment(value: 7, label: Text('7日')),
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
                '时间',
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              d.shortLabel,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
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
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: d.isToday ? Colors.white : c.inkMuted,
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
