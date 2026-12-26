import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';

enum _HelpTab { demos, keys }

Future<void> showShortcutsHelpDialog(
  BuildContext context, {
  required bool isMac,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _ShortcutsHelpDialog(isMac: isMac),
  );
}

class _ShortcutsHelpDialog extends StatefulWidget {
  const _ShortcutsHelpDialog({required this.isMac});

  final bool isMac;

  @override
  State<_ShortcutsHelpDialog> createState() => _ShortcutsHelpDialogState();
}

class _ShortcutsHelpDialogState extends State<_ShortcutsHelpDialog> {
  _HelpTab _tab = _HelpTab.demos;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final mod = (widget.isMac && !kIsWeb) ? '⌘' : 'Ctrl+';

    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.hair),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  OnCueSegmented<_HelpTab>(
                    key: const ValueKey('help-modal-tabs'),
                    value: _tab,
                    compact: true,
                    options: [
                      OnCueSegmentedOption(
                        value: _HelpTab.demos,
                        label: l10n.navHelpTabDemos,
                      ),
                      OnCueSegmentedOption(
                        value: _HelpTab.keys,
                        label: l10n.navHelpTabKeys,
                      ),
                    ],
                    onChanged: (next) => setState(() => _tab = next),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: l10n.commonClose,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, size: 18, color: c.inkMuted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: _tab == _HelpTab.demos
                      ? _HelpDemosGallery(mod: mod)
                      : _HelpShortcutsList(mod: mod),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpDemosGallery extends StatelessWidget {
  const _HelpDemosGallery({required this.mod});

  final String mod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = <Widget>[
      _DemoCard(
        title: l10n.navDemoSlotCreateTitle,
        scene: _MiniSlotCreateScene(badgeLabel: l10n.navDemoSlotCreateBadge),
      ),
      _DemoCard(
        title: l10n.navDemoLockTitle,
        scene: _MiniLockScene(
          taskTitle: l10n.navDemoLockTask,
          badgeLabel: l10n.navDemoLockBadge,
        ),
      ),
      _DemoCard(
        title: l10n.navDemoNegotiateTitle,
        scene: _MiniNegotiateScene(
          taskTitle: l10n.navDemoNegotiateTask,
          followUpTitle: l10n.navDemoNegotiateFollowUp,
          shiftLabel: l10n.navDemoNegotiateShift,
        ),
      ),
      _DemoCard(
        title: l10n.navDemoSearchTitle,
        scene: _MiniSearchScene(
          placeholder: l10n.navSearchPlaceholder,
          shortcut: '${mod}K',
          resultLabel: l10n.navDemoSearchResult,
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 460) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                cards[i],
              ],
            ],
          );
        }
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 12),
                Expanded(child: cards[1]),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cards[2]),
                const SizedBox(width: 12),
                Expanded(child: cards[3]),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({required this.title, required this.scene});

  final String title;
  final Widget scene;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hair),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: c.brand,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: OnCueTextStyles.labelWeight,
                    color: c.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 92,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.hair),
            ),
            child: scene,
          ),
        ],
      ),
    );
  }
}

class _MiniSlotCreateScene extends StatelessWidget {
  const _MiniSlotCreateScene({required this.badgeLabel});

  final String badgeLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: c.canvas,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: c.hair),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 4,
                    width: 18,
                    decoration: BoxDecoration(
                      color: c.hairStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (i == 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: c.brandSoft,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: c.brand),
                      ),
                      child: Text(
                        badgeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: OnCueTextStyles.emphasisWeight,
                          color: c.brand,
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 18,
                      decoration: BoxDecoration(
                        color: c.surfaceSubtle,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniLockScene extends StatelessWidget {
  const _MiniLockScene({required this.taskTitle, required this.badgeLabel});

  final String taskTitle;
  final String badgeLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.hair),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 30,
              decoration: BoxDecoration(
                color: c.brand,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          taskTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: OnCueTextStyles.emphasisWeight,
                            color: c.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: c.warnSoft,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: OnCueTextStyles.emphasisWeight,
                            color: c.warn,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '15:00–16:30',
                    style: OnCueTextStyles.monoNum(
                      TextStyle(fontSize: 9.5, color: c.inkMuted),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: c.warnSoft,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: c.warnBorder),
              ),
              child: Icon(Icons.lock_outline, size: 13, color: c.warn),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniNegotiateScene extends StatelessWidget {
  const _MiniNegotiateScene({
    required this.taskTitle,
    required this.followUpTitle,
    required this.shiftLabel,
  });

  final String taskTitle;
  final String followUpTitle;
  final String shiftLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: c.brandSoft,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: c.brand),
          ),
          child: Text(
            taskTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: OnCueTextStyles.emphasisWeight,
              color: c.brand,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: c.warnSoft,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: c.warnBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        followUpTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: OnCueTextStyles.labelWeight,
                          color: c.warn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      shiftLabel,
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: OnCueTextStyles.emphasisWeight,
                        color: c.warn,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniSearchScene extends StatelessWidget {
  const _MiniSearchScene({
    required this.placeholder,
    required this.shortcut,
    required this.resultLabel,
  });

  final String placeholder;
  final String shortcut;
  final String resultLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: c.hairStrong),
          ),
          child: Row(
            children: [
              Icon(Icons.search, size: 12, color: c.inkMuted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9.5, color: c.inkSec),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: c.sidebar,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: c.hair),
                ),
                child: Text(
                  shortcut,
                  style: OnCueTextStyles.monoNum(
                    TextStyle(fontSize: 8.5, color: c.inkMuted),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: c.surfaceSubtle,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(Icons.north_east, size: 11, color: c.brand),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  resultLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9.5, color: c.inkSec),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HelpShortcutsList extends StatelessWidget {
  const _HelpShortcutsList({required this.mod});

  final String mod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = <(String, List<(String, String)>)>[
      (
        l10n.navShortcutGroupGlobal,
        [
          ('${mod}K', l10n.navShortcutSearch),
          ('${mod}N', l10n.navShortcutNew),
          ('1 / 2 / 3', l10n.navShortcutViews),
          ('${mod}R', l10n.navShortcutRefresh),
          ('?', l10n.navShortcutHelp),
          ('Esc', l10n.navShortcutClose),
        ],
      ),
      (
        l10n.navShortcutGroupSchedule,
        [
          ('← / → / T', l10n.navShortcutShiftWeek),
          ('E', l10n.navShortcutReadyOnly),
          if (OnCueTextStyles.isDesktop) ...[
            ('C', l10n.navFocusInput),
            ('J / K', l10n.navCycleTasks),
            ('Enter / Space', l10n.navOpenTask),
            ('L', l10n.navToggleLock),
          ],
          ('${mod}S', l10n.navShortcutSave),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var gIdx = 0; gIdx < groups.length; gIdx++) ...[
          if (gIdx > 0) const SizedBox(height: 16),
          Text(
            groups[gIdx].$1,
            style: TextStyle(
              fontSize: 11,
              fontWeight: OnCueTextStyles.emphasisWeight,
              color: context.oncueColors.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (final item in groups[gIdx].$2)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: context.oncueColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.$2,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.oncueColors.inkSec,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.oncueColors.surface,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: context.oncueColors.hair),
                    ),
                    child: Text(
                      item.$1,
                      style: OnCueTextStyles.monoNum(
                        TextStyle(
                          fontSize: 11,
                          fontWeight: OnCueTextStyles.labelWeight,
                          color: context.oncueColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
