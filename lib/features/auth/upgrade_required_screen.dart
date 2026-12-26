import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';
import 'auth_controller.dart';

class ServerUpgradeRequiredScreen extends ConsumerWidget {
  const ServerUpgradeRequiredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final version =
        ref.watch(
          authControllerProvider.select((s) => s.capabilities?.serverVersion),
        ) ??
        '';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.system_update_alt, size: 36, color: c.warn),
                      const SizedBox(height: 12),
                      Text(
                        l10n.upgradeTitle,
                        textAlign: TextAlign.center,
                        style: OnCueTextStyles.cardTitle(c),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.upgradeBody(version.isEmpty ? 'unknown' : version),
                        textAlign: TextAlign.center,
                        style: OnCueTextStyles.bodyMuted(c),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        key: const ValueKey('upgrade-refresh-btn'),
                        onPressed: () =>
                            ref.read(authControllerProvider.notifier).refresh(),
                        child: Text(l10n.upgradeRefreshBtn),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        key: const ValueKey('upgrade-switch-server-btn'),
                        onPressed: () => context.go('/instances'),
                        child: Text(l10n.upgradeSwitchServerBtn),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
