import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_build_flags.dart';
import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/language_switcher.dart';
import '../auth/auth_controller.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _connecting = false;
  String? _errorText;

  Future<void> _connectDefaultServer(DefaultServerConfig config) async {
    setState(() {
      _connecting = true;
      _errorText = null;
    });

    try {
      final prober = ref.read(capabilitiesProberProvider);
      final caps = await prober(config.url);
      await ref
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(
            baseUrl: config.url,
            name: config.name,
            siteName: caps.site?.siteName,
            siteSubtitle: caps.site?.siteSubtitle,
          );
      await ref.read(authControllerProvider.notifier).refresh();
      if (!mounted) return;
      final authState = ref.read(authControllerProvider);
      context.go(authState.isAuthenticated ? '/schedule' : '/auth');
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() => _errorText = localizeApiProblem(e, context.l10n));
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _errorText = formatLocalizedError(
          e,
          context.l10n,
          fallback: context.l10n.welcomeConnectFailed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _connecting = false);
      }
    }
  }

  Widget _buildShowcase(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.brandSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.brandBorder),
              ),
              child: const CueMark(size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OnCue',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: OnCueTextStyles.headingWeight,
                      color: c.ink,
                    ),
                  ),
                  Text(
                    l10n.welcomeSubtitle,
                    style: TextStyle(fontSize: 13, color: c.inkMuted),
                  ),
                ],
              ),
            ),
            const LanguageSwitcherButton(),
          ],
        ),
        const SizedBox(height: 22),
        _FeatureItem(
          icon: Icons.calendar_view_week_outlined,
          title: l10n.welcomeFeatViewsTitle,
          description: l10n.welcomeFeatViewsDesc,
        ),
        const SizedBox(height: 14),
        _FeatureItem(
          icon: Icons.compare_arrows_outlined,
          title: l10n.welcomeFeatNegTitle,
          description: l10n.welcomeFeatNegDesc,
        ),
        const SizedBox(height: 14),
        _FeatureItem(
          icon: Icons.notifications_active_outlined,
          title: l10n.welcomeFeatSyncTitle,
          description: l10n.welcomeFeatSyncDesc,
        ),
      ],
    );
  }

  Widget _buildActions(
    BuildContext context, {
    required DefaultServerConfig? defaultServer,
    required int savedInstanceCount,
  }) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          defaultServer != null
              ? l10n.welcomeActionTitleDefault
              : l10n.welcomeActionTitleSelfHost,
          style: TextStyle(
            fontSize: 16,
            fontWeight: OnCueTextStyles.headingWeight,
            color: c.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          defaultServer != null
              ? l10n.welcomeActionDescDefault
              : l10n.welcomeActionDescSelfHost,
          style: TextStyle(fontSize: 12, color: c.inkMuted, height: 1.5),
        ),
        if (_errorText != null && defaultServer != null) ...[
          const SizedBox(height: 14),
          Container(
            key: const ValueKey('welcome-error-banner'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.dangerSoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.danger.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, size: 16, color: c.danger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.welcomeConnectErrorTitle(defaultServer.name),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: OnCueTextStyles.emphasisWeight,
                              color: c.danger,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _errorText!,
                            style: TextStyle(fontSize: 12, color: c.danger),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const ValueKey('welcome-fallback-self-hosted-btn'),
                    onPressed: _connecting
                        ? null
                        : () => context.go('/instances'),
                    child: Text(l10n.welcomeFallbackSelfHosted),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        if (defaultServer != null) ...[
          FilledButton.icon(
            key: const ValueKey('welcome-connect-default-btn'),
            onPressed: _connecting
                ? null
                : () => _connectDefaultServer(defaultServer),
            icon: _connecting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login, size: 18),
            label: Text(
              _connecting ? l10n.welcomeConnecting : l10n.welcomeSignInDefault,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('welcome-self-hosted-btn'),
            onPressed: _connecting ? null : () => context.go('/instances'),
            icon: const Icon(Icons.dns_outlined, size: 18),
            label: Text(l10n.welcomeConnectSelfHosted),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.welcomeDefaultNote(defaultServer.name),
            style: TextStyle(fontSize: 11, color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          FilledButton.icon(
            key: const ValueKey('welcome-self-hosted-btn'),
            onPressed: () => context.go('/instances'),
            icon: const Icon(Icons.dns_outlined, size: 18),
            label: Text(l10n.welcomeConnectServerBtn),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.welcomeSelfHostNote,
            style: TextStyle(fontSize: 11, color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
        ],
        if (savedInstanceCount > 0) ...[
          const SizedBox(height: 6),
          TextButton(
            onPressed: _connecting ? null : () => context.go('/instances'),
            child: Text(l10n.welcomeManageSaved(savedInstanceCount)),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final defaultServer = ref.watch(defaultServerConfigProvider);
    final savedCount = ref.watch(
      instanceRegistryProvider.select((s) => s.instances.length),
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 820 : 460),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(wide ? 28 : 20),
                      child: wide
                          ? IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: _buildShowcase(context),
                                  ),
                                  VerticalDivider(
                                    width: 40,
                                    thickness: 1,
                                    color: c.hair,
                                  ),
                                  Expanded(
                                    flex: 5,
                                    child: Center(
                                      child: _buildActions(
                                        context,
                                        defaultServer: defaultServer,
                                        savedInstanceCount: savedCount,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildShowcase(context),
                                Divider(height: 32, color: c.hair),
                                _buildActions(
                                  context,
                                  defaultServer: defaultServer,
                                  savedInstanceCount: savedCount,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: c.surfaceSubtle,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.hair),
          ),
          child: Icon(icon, size: 17, color: c.brand),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: OnCueTextStyles.emphasisWeight,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: c.inkSec, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
