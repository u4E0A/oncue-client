import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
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
    final l10n = context.l10n;
    final hasIssue =
        impact.hasHardConflict ||
        impact.causesCascade ||
        impact.hasNegotiableConflict;
    final shiftCount = impact.downstreamImpacts
        .where((d) => d.requiresShift)
        .length;
    final message = impact.hasHardConflict
        ? (isProposal
              ? l10n.rippleProposalHardConflict
              : l10n.rippleHardConflict)
        : impact.causesCascade
        ? (isProposal
              ? l10n.rippleProposalCascade(shiftCount)
              : l10n.rippleCascade(shiftCount))
        : impact.hasNegotiableConflict
        ? l10n.rippleNegotiable
        : (isProposal ? l10n.rippleProposalClear : l10n.rippleClear);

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
