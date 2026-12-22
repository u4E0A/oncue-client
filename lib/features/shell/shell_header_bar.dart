import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/sse_client.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';

class DesktopShellHeader extends StatelessWidget {
  const DesktopShellHeader({
    super.key,
    required this.title,
    required this.headerSummary,
    required this.sseState,
    required this.sseNotice,
    required this.isMac,
    required this.availableWidth,
    required this.onOpenSearch,
    required this.onReconnectSse,
    required this.onShowShortcutsHelp,
  });

  final String title;
  final String? headerSummary;
  final SseConnectionState sseState;
  final String? sseNotice;
  final bool isMac;
  final double availableWidth;
  final VoidCallback onOpenSearch;
  final VoidCallback onReconnectSse;
  final VoidCallback onShowShortcutsHelp;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final shortcutLabel = isMac ? '⌘K' : 'Ctrl+K';

    return AppBar(
      title: Row(
        children: [
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: c.hair),
            ),
            child: Text(
              formatTodayStamp(),
              style: OnCueTextStyles.monoNum(
                TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: c.inkSec,
                ),
              ),
            ),
          ),
          if (headerSummary != null &&
              headerSummary!.isNotEmpty &&
              availableWidth >= OnCueTokens.breakpointTablet) ...[
            const SizedBox(width: 8),
            OnCueBadge(
              label: headerSummary!,
              color: c.inkSec,
              backgroundColor: c.sidebar,
              borderColor: c.hair,
              borderRadius: OnCueTokens.radiusPill,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            ),
          ],
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: OutlinedButton.icon(
            key: const ValueKey('shell-search-btn'),
            onPressed: onOpenSearch,
            style: OutlinedButton.styleFrom(
              backgroundColor: c.surface,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
            ),
            icon: Icon(Icons.search, size: 15, color: c.inkMuted),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '搜索任务、资料…',
                  style: TextStyle(fontSize: 12, color: c.inkSec),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: c.sidebar,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: c.hair),
                  ),
                  child: Text(
                    shortcutLabel,
                    style: OnCueTextStyles.monoNum(
                      TextStyle(fontSize: 10, color: c.inkMuted),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: SseStatusPill(
            state: sseState,
            tooltip: sseNotice,
            onTap: onReconnectSse,
          ),
        ),
        IconButton(
          tooltip: '键盘快捷键',
          onPressed: onShowShortcutsHelp,
          icon: const Icon(Icons.help_outline, size: 18),
        ),
        const SizedBox(width: 6),
      ],
    );
  }
}

class MobileShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MobileShellAppBar({
    super.key,
    required this.title,
    required this.sseState,
    required this.sseNotice,
    required this.onOpenSearch,
    required this.onReconnectSse,
  });

  final String title;
  final SseConnectionState sseState;
  final String? sseNotice;
  final VoidCallback onOpenSearch;
  final VoidCallback onReconnectSse;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: 14,
      title: Row(
        children: [
          const CueMark(size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          key: const ValueKey('shell-search-btn'),
          tooltip: '搜索',
          onPressed: onOpenSearch,
          icon: const Icon(Icons.search, size: 20),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SseStatusPill(
            state: sseState,
            tooltip: sseNotice,
            onTap: onReconnectSse,
          ),
        ),
      ],
    );
  }
}

class AnnouncementBanner extends StatelessWidget {
  const AnnouncementBanner({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return OnCueBanner(
      icon: Icons.campaign_outlined,
      tone: OnCueBannerTone.brand,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      message: message,
      trailing: IconButton(
        tooltip: '关闭公告',
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(),
        padding: const EdgeInsets.all(2),
        onPressed: onDismiss,
        icon: Icon(Icons.close, size: 15, color: c.brand),
      ),
    );
  }
}

Future<void> showShortcutsHelpDialog(
  BuildContext context, {
  required bool isMac,
}) {
  final mod = (isMac && !kIsWeb) ? '⌘' : 'Ctrl+';
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final c = ctx.oncueColors;
      final items = <(String, String)>[
        ('${mod}K', '打开全局搜索与快速命令'),
        ('${mod}N', '快速新建日程任务'),
        ('${mod}R', '刷新当前工作区数据'),
        ('${mod}1 / 2 / 3', '切换时间轴 / 7日周视图 / 状态看板'),
      ];
      return AlertDialog(
        title: const Text('键盘快捷键'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: items
                .map(
                  (pair) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: c.surfaceSubtle,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: c.hairStrong),
                          ),
                          child: Text(
                            pair.$1,
                            style: OnCueTextStyles.monoNum(
                              TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: c.ink,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            pair.$2,
                            style: TextStyle(fontSize: 12, color: c.inkSec),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('知道了'),
          ),
        ],
      );
    },
  );
}
