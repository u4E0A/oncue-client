import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';

class RippleImpactBanner extends StatelessWidget {
  const RippleImpactBanner({
    super.key,
    required this.impact,
    this.isProposal = false,
  });

  final RippleImpact impact;
  final bool isProposal;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final hasIssue = impact.hasHardConflict || impact.causesCascade;
    final shiftCount = impact.downstreamImpacts
        .where((d) => d.requiresShift)
        .length;
    final message = impact.hasHardConflict
        ? (isProposal ? '建议时段存在已锁定冲突，对方审批前请留意' : '目标时段与已锁定日程冲突，无法保存')
        : impact.causesCascade
        ? (isProposal
              ? '建议时段将带动 $shiftCount 项后续任务顺延'
              : '将带动 $shiftCount 项后续任务顺延')
        : (isProposal ? '建议时段余量充足，不会顺延后续任务' : '余量充足，无需顺延后续任务');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: hasIssue ? c.warnSoft : c.readySoft,
        borderRadius: BorderRadius.circular(OnCueTokens.radiusMd),
      ),
      child: Text(
        message,
        style: TextStyle(fontSize: 12, color: hasIssue ? c.warn : c.ready),
      ),
    );
  }
}
