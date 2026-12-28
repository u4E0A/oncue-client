import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';

import 'schedule_focus.dart';

class WeekTaskBlock extends StatelessWidget {
  const WeekTaskBlock({
    super.key,
    this.owner,
    required this.task,
    this.segment,
    required this.scope,
    required this.top,
    required this.left,
    required this.width,
    required this.height,
    required this.onTap,
    this.dragWrapper,
  });

  final String? owner;
  final TaskCard task;
  final DayTimeSegment<TaskCard>? segment;
  final Scope? scope;
  final double top;
  final double left;
  final double width;
  final double height;
  final VoidCallback onTap;
  final Widget Function(Widget child)? dragWrapper;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final accent = parseHexColor(scope?.accentColor, fallback: c.brand);
    final meta = TaskStateMeta.of(task.state, c, l10n: l10n);
    final isHardLocked = task.rigidity == Rigidity.hardLock;
    final desktop = OnCueTextStyles.isDesktop;
    final continuesBefore = segment?.continuesBefore ?? false;
    final continuesAfter = segment?.continuesAfter ?? false;
    final scopeLabel = scope?.localizedLabel(l10n);
    final rawContextLabel = [?scopeLabel, ?owner].join(' · ');
    final contextLabel = continuesBefore
        ? [
            '↳ ${l10n.weekContinuedFromPrev}',
            if (rawContextLabel.isNotEmpty) rawContextLabel,
          ].join(' · ')
        : rawContextLabel;
    final time = continuesBefore && segment != null
        ? '00:00–${formatClockHHMM(segment!.endMin)}'
        : formatTimeRange(
            task.dueAt,
            task.durationMinutes,
            task.timeMode,
            locale: locale,
            l10n: l10n,
            showShortRanges: desktop,
          );
    final scaler = MediaQuery.textScalerOf(context);
    final showContext =
        (continuesBefore || desktop || (height >= 56 && width >= 70)) &&
        contextLabel.isNotEmpty &&
        height - 8 >=
            (scaler.scale(10) + scaler.scale(11) + scaler.scale(9)) * 1.15;
    final textWidth =
        (width - 15 - (isHardLocked ? 10 : 0)) * 9 / scaler.scale(9);
    final showState = textWidth >= (time.length > 5 ? 106 : 76);
    final compactTime =
        !continuesBefore &&
            !time.contains(l10n.dateNextDayShort) &&
            textWidth < 60 &&
            time.contains('–')
        ? time.split('–').first
        : time;
    const r = Radius.circular(OnCueTokens.radiusSm);
    final borderRadius = BorderRadius.vertical(
      top: continuesBefore ? Radius.zero : r,
      bottom: continuesAfter ? Radius.zero : r,
    );

    final body = Tooltip(
      triggerMode: !desktop && dragWrapper != null
          ? TooltipTriggerMode.manual
          : null,
      message: desktop
          ? [
              task.title,
              if (contextLabel.isNotEmpty) contextLabel,
              '$time · ${meta.label} · ${isHardLocked ? l10n.rigidityLocked : l10n.rigidityNegotiable}',
            ].join('\n')
          : owner == null
          ? task.title
          : '${task.title} · $owner',
      child: Material(
        color: task.state == TaskState.waiting ? c.surfaceSubtle : c.surface,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(color: desktop ? c.hair : c.hairStrong),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                if (isHardLocked)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: HardLockStripeOverlay(
                        stripeColor: c.ink.withValues(alpha: 0.055),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Container(width: 3, color: accent),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 3,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (showContext)
                              Text(
                                contextLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 1.15,
                                  color: c.accentText(accent),
                                ),
                              ),
                            Flexible(
                              child: Text(
                                owner == null || desktop || showContext
                                    ? task.title
                                    : '${task.title} · $owner',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  height: desktop ? 1.15 : null,
                                  fontWeight: OnCueTextStyles.emphasisWeight,
                                  color: task.state == TaskState.waiting
                                      ? c.inkMuted
                                      : c.ink,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  flex: time.length > 5 ? 3 : 2,
                                  child: Text(
                                    compactTime,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: OnCueTextStyles.monoNum(
                                      TextStyle(
                                        fontSize: 9,
                                        height: desktop ? 1.15 : null,
                                        color: c.inkMuted,
                                      ),
                                    ),
                                  ),
                                ),
                                if (showState)
                                  Flexible(
                                    flex: 2,
                                    child: Text(
                                      meta.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9,
                                        height: 1.15,
                                        color: meta.color,
                                      ),
                                    ),
                                  ),
                                if (isHardLocked)
                                  Icon(Icons.lock, size: 10, color: meta.color),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Positioned(
      top: top,
      left: left,
      width: width,
      height: height,
      child: ScheduleFocus(
        task: task,
        onOpen: onTap,
        child: dragWrapper?.call(body) ?? body,
      ),
    );
  }
}
