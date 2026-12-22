import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_build_flags.dart';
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
      setState(() => _errorText = e.userMessage);
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _errorText = formatFriendlyError(
          e,
          fallback: '连接服务器失败，请检查网络或改用自部署服务器',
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
                      fontWeight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                  Text(
                    '个人与团队日程协调工作台',
                    style: TextStyle(fontSize: 13, color: c.inkMuted),
                  ),
                ],
              ),
            ),
            const LanguageSwitcherButton(),
          ],
        ),
        const SizedBox(height: 22),
        const _FeatureItem(
          icon: Icons.calendar_view_week_outlined,
          title: '时间轴、周视图与看板',
          description: '一处掌握每日排期与本周弹性任务，断网也能查阅近期日程',
        ),
        const SizedBox(height: 14),
        const _FeatureItem(
          icon: Icons.compare_arrows_outlined,
          title: '待处理协商与排期影响预览',
          description: '确认、改期或转派一目了然，修改时间前先看关联冲突',
        ),
        const SizedBox(height: 14),
        const _FeatureItem(
          icon: Icons.notifications_active_outlined,
          title: '多端实时同步与到点提醒',
          description: '桌面托盘常驻、移动端合规定时提醒，重要变更及时送达',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          defaultServer != null ? '开始使用' : '连接你的 OnCue 服务',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: c.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          defaultServer != null
              ? '使用官方云服务直接登录注册，或接入团队自部署实例。'
              : '连接到自部署或团队托管的 OnCue 服务端后即可同步日程与协作。',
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
                            '暂时无法连接到默认服务（${defaultServer.name}）',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
                    child: const Text('改用自部署服务器'),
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
            label: Text(_connecting ? '正在连接…' : '登录 / 注册 OnCue'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('welcome-self-hosted-btn'),
            onPressed: _connecting ? null : () => context.go('/instances'),
            icon: const Icon(Icons.dns_outlined, size: 18),
            label: const Text('连接自部署 / 团队服务器'),
          ),
          const SizedBox(height: 12),
          Text(
            '默认连接 ${defaultServer.name} · 随时可切换至自部署服务器',
            style: TextStyle(fontSize: 11, color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          FilledButton.icon(
            key: const ValueKey('welcome-self-hosted-btn'),
            onPressed: () => context.go('/instances'),
            icon: const Icon(Icons.dns_outlined, size: 18),
            label: const Text('连接 OnCue 服务器'),
          ),
          const SizedBox(height: 12),
          Text(
            '支持连接自部署或团队托管的 OnCue 服务端',
            style: TextStyle(fontSize: 11, color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
        ],
        if (savedInstanceCount > 0) ...[
          const SizedBox(height: 6),
          TextButton(
            onPressed: _connecting ? null : () => context.go('/instances'),
            child: Text('管理已保存的服务器 ($savedInstanceCount)'),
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
                  fontWeight: FontWeight.w600,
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
