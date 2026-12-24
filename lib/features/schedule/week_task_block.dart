import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/theme/task_state_meta.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';

class WeekTaskBlock extends StatelessWidget {
  const WeekTaskBlock({
    super.key,
    this.owner,
    required this.task,
    required this.scope,
    required this.top,
    required this.left,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final String? owner;
  final TaskCard task;
  final Scope? scope;
  final double top;
  final double left;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final locale = context.appLocale;
    final accent = parseHexColor(scope?.accentColor, fallback: c.brand);
    final meta = TaskStateMeta.of(task.state, c, l10n: l10n);
    final isHardLocked = task.rigidity == Rigidity.hardLock;

    return Positioned(
      top: top,
      left: left,
      width: width,
      height: height,
      child: Tooltip(
        message: owner == null ? task.title : '${task.title} · $owner',
        child: Material(
          color: task.state == TaskState.waiting ? c.surfaceSubtle : c.surface,
          borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(OnCueTokens.radiusSm),
                border: Border.all(color: c.hairStrong),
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
                              Text(
                                owner == null
                                    ? task.title
                                    : '${task.title} · $owner',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: task.state == TaskState.waiting
                                      ? c.inkMuted
                                      : c.ink,
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatTimeRange(
                                        task.dueAt,
                                        task.durationMinutes,
                                        task.timeMode,
                                        locale: locale,
                                        l10n: l10n,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: OnCueTextStyles.monoNum(
                                        TextStyle(
                                          fontSize: 9,
                                          color: c.inkMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (isHardLocked)
                                    Icon(
                                      Icons.lock,
                                      size: 10,
                                      color: meta.color,
                                    ),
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
      ),
    );
  }
}
