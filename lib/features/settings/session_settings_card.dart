import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';

final sessionsProvider = FutureProvider<List<AuthSessionInfo>>((ref) async {
  final isAuthenticated = ref.watch(
    authControllerProvider.select((s) => s.isAuthenticated),
  );
  final api = ref.watch(apiClientProvider);
  if (!isAuthenticated || api == null) return const <AuthSessionInfo>[];
  return api.listSessions();
});

class SessionSettingsCard extends ConsumerWidget {
  const SessionSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = context.appLocale;
    final c = context.oncueColors;
    final isOfflineSession = ref.watch(
      authControllerProvider.select((s) => s.isOfflineSession),
    );
    final sessionsAsync = ref.watch(sessionsProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.settingsSessionsTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: isOfflineSession
                      ? null
                      : () async {
                          final ok = await showConfirmDialog(
                            context: context,
                            title: l10n.settingsSessionsSignOutOthersTitle,
                            message: l10n.settingsSessionsSignOutOthersMsg,
                            confirmLabel:
                                l10n.settingsSessionsSignOutOthersConfirm,
                            destructive: true,
                          );
                          if (!ok || !context.mounted) return;
                          final api = ref.read(apiClientProvider);
                          if (api == null) return;
                          try {
                            final count = await api.logoutAll(
                              keepCurrent: true,
                            );
                            if (!context.mounted) return;
                            ref.invalidate(sessionsProvider);
                            showOnCueSnackBar(
                              context,
                              l10n.settingsSessionsRevokedCount(count),
                            );
                          } on ApiProblemException catch (e) {
                            if (context.mounted) {
                              await showApiErrorOrQuotaDialog(
                                context: context,
                                ref: ref,
                                error: e,
                              );
                            }
                          }
                        },
                  child: Text(l10n.settingsSessionsSignOutOthers),
                ),
              ],
            ),
            const SizedBox(height: 8),
            sessionsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(8),
                child: LinearProgressIndicator(),
              ),
              error: (e, _) => Text(
                formatLocalizedError(
                  e,
                  l10n,
                  fallback: l10n.settingsSessionsOffline,
                ),
                style: TextStyle(fontSize: 12, color: c.inkMuted),
              ),
              data: (sessions) {
                if (sessions.isEmpty) {
                  return Text(
                    l10n.settingsSessionsEmpty,
                    style: TextStyle(fontSize: 12, color: c.inkMuted),
                  );
                }
                return Column(
                  children: sessions.map((s) {
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              s.isCurrent
                                  ? l10n.settingsSessionCurrentTitle
                                  : l10n.settingsSessionOtherTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.ink,
                              ),
                            ),
                          ),
                          if (s.isCurrent) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: c.readySoft,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                l10n.settingsSessionCurrentBadge,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: c.ready,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsSessionMeta(
                              formatShortDateTime(s.createdAt, locale: locale),
                              formatShortDateTime(s.expiresAt, locale: locale),
                            ),
                            style: TextStyle(fontSize: 11, color: c.inkMuted),
                          ),
                          Text(
                            l10n.settingsSessionIdLine(s.sessionId),
                            style: OnCueTextStyles.monoNum(
                              TextStyle(fontSize: 10, color: c.inkFaint),
                            ),
                          ),
                        ],
                      ),
                      trailing: s.isCurrent
                          ? null
                          : TextButton(
                              onPressed: () async {
                                final ok = await showConfirmDialog(
                                  context: context,
                                  title: l10n.settingsSessionRevokeTitle,
                                  message: l10n.settingsSessionRevokeMsg,
                                  confirmLabel:
                                      l10n.settingsSessionRevokeConfirm,
                                  destructive: true,
                                );
                                if (!ok || !context.mounted) return;
                                final api = ref.read(apiClientProvider);
                                if (api == null) return;
                                try {
                                  await api.revokeSession(s.sessionId);
                                  if (!context.mounted) return;
                                  ref.invalidate(sessionsProvider);
                                } on ApiProblemException catch (e) {
                                  if (context.mounted) {
                                    await showApiErrorOrQuotaDialog(
                                      context: context,
                                      ref: ref,
                                      error: e,
                                    );
                                  }
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: c.danger,
                              ),
                              child: Text(l10n.settingsSessionRevokeBtn),
                            ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
