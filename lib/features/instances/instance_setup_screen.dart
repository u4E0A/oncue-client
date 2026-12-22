import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/server_instance.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/cue_mark.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';

class InstanceSetupScreen extends ConsumerStatefulWidget {
  const InstanceSetupScreen({super.key});

  @override
  ConsumerState<InstanceSetupScreen> createState() =>
      _InstanceSetupScreenState();
}

class _InstanceSetupScreenState extends ConsumerState<InstanceSetupScreen> {
  final _urlController = TextEditingController();
  final _nameController = TextEditingController();

  bool _probing = false;
  bool _saving = false;
  String? _errorText;
  Capabilities? _probedCaps;
  String? _probedNormalizedUrl;

  @override
  void initState() {
    super.initState();
    final active = ref.read(instanceRegistryProvider).activeInstance;
    if (active != null) {
      _urlController.text = active.baseUrl;
      _nameController.text = active.name;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _probe() async {
    setState(() {
      _errorText = null;
      _probedCaps = null;
      _probedNormalizedUrl = null;
    });
    final String normalized;
    try {
      normalized = normalizeServerUrl(_urlController.text);
    } on FormatException catch (e) {
      setState(() => _errorText = e.message);
      return;
    }

    setState(() => _probing = true);
    try {
      final prober = ref.read(capabilitiesProberProvider);
      final caps = await prober(normalized);
      if (!mounted) return;
      setState(() {
        _probedCaps = caps;
        _probedNormalizedUrl = normalized;
        if (_nameController.text.trim().isEmpty &&
            caps.site != null &&
            caps.site!.siteName.trim().isNotEmpty) {
          _nameController.text = caps.site!.siteName.trim();
        }
      });
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() => _errorText = e.userMessage);
    } catch (e) {
      if (!mounted) return;
      setState(
        () =>
            _errorText = formatFriendlyError(e, fallback: '连接服务器失败，请检查地址是否正确'),
      );
    } finally {
      if (mounted) setState(() => _probing = false);
    }
  }

  Future<void> _saveAndConnect() async {
    final String normalized;
    try {
      normalized = normalizeServerUrl(_urlController.text);
    } on FormatException catch (e) {
      setState(() => _errorText = e.message);
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      var caps = _probedCaps;
      if (caps == null || _probedNormalizedUrl != normalized) {
        caps = await ref.read(capabilitiesProberProvider)(normalized);
      }
      await ref
          .read(instanceRegistryProvider.notifier)
          .upsertAndActivate(
            baseUrl: normalized,
            name: _nameController.text.trim(),
            siteName: caps.site?.siteName,
            siteSubtitle: caps.site?.siteSubtitle,
          );
      await ref.read(authControllerProvider.notifier).refresh();
      if (!mounted) return;
      final authState = ref.read(authControllerProvider);
      if (authState.isAuthenticated) {
        context.go('/schedule');
      } else {
        context.go('/auth');
      }
    } on ApiProblemException catch (e) {
      if (!mounted) return;
      setState(() => _errorText = e.userMessage);
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _errorText = formatFriendlyError(e, fallback: '保存或连接服务器失败，请稍后重试'),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final registry = ref.watch(instanceRegistryProvider);
    final defaultServer = ref.watch(defaultServerConfigProvider);
    final hasRouter = GoRouter.maybeOf(context) != null;
    final instances = registry.instances;
    final activeId = registry.activeInstanceId;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const CueMark(size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '连接 OnCue 服务器',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: c.ink,
                              ),
                            ),
                            Text(
                              '输入你的服务器地址以开始使用',
                              style: TextStyle(fontSize: 12, color: c.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      if (instances.isEmpty && hasRouter)
                        TextButton.icon(
                          key: const ValueKey('instances-back-welcome-btn'),
                          onPressed: () => context.go('/welcome'),
                          icon: const Icon(Icons.arrow_back, size: 16),
                          label: const Text('返回'),
                        ),
                      if (instances.isNotEmpty &&
                          ref.watch(authControllerProvider).isAuthenticated)
                        TextButton(
                          onPressed: () => context.go('/schedule'),
                          child: const Text('返回工作台'),
                        ),
                      const LanguageSwitcherButton(),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '服务器地址',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.inkSec,
                                  ),
                                ),
                              ),
                              if (defaultServer != null)
                                TextButton(
                                  key: const ValueKey(
                                    'fill-default-server-btn',
                                  ),
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _urlController.text = defaultServer.url;
                                      _nameController.text = defaultServer.name;
                                      _probedCaps = null;
                                      _errorText = null;
                                    });
                                  },
                                  child: Text('使用默认服务 (${defaultServer.name})'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            key: const ValueKey('server-url-input'),
                            controller: _urlController,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              hintText: 'https://oncue.example.com 或 http://127.0.0.1:8000',
                              prefixIcon: Icon(Icons.dns_outlined, size: 18),
                            ),
                            onChanged: (_) {
                              if (_probedCaps != null) {
                                setState(() => _probedCaps = null);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '备注名称（选填）',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: c.inkSec,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            key: const ValueKey('server-name-input'),
                            controller: _nameController,
                            decoration: const InputDecoration(
                              hintText: '例如：团队工作区、个人服务器',
                            ),
                          ),
                          if (_errorText != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: c.dangerSoft,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: c.danger.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: 16,
                                    color: c.danger,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorText!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_probedCaps != null) ...[
                            const SizedBox(height: 14),
                            _CapabilitiesPreviewCard(caps: _probedCaps!),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              OutlinedButton.icon(
                                key: const ValueKey('probe-server-btn'),
                                onPressed: (_probing || _saving)
                                    ? null
                                    : _probe,
                                icon: _probing
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.wifi_tethering,
                                        size: 16,
                                      ),
                                label: Text(_probing ? '检测中…' : '测试连接'),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  key: const ValueKey('save-server-btn'),
                                  onPressed: (_probing || _saving)
                                      ? null
                                      : _saveAndConnect,
                                  child: Text(_saving ? '正在连接…' : '连接并继续'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (instances.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      '已保存的服务器 (${instances.length})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...instances.map((inst) {
                      final isActive = inst.id == activeId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: isActive
                                  ? c.brandSoft
                                  : c.surfaceSubtle,
                              child: Icon(
                                isActive
                                    ? Icons.check_circle
                                    : Icons.cloud_outlined,
                                size: 17,
                                color: isActive ? c.brand : c.inkMuted,
                              ),
                            ),
                            title: Text(
                              inst.displayLabel,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.ink,
                              ),
                            ),
                            subtitle: Text(
                              inst.baseUrl,
                              style: OnCueTextStyles.monoNum(
                                TextStyle(fontSize: 11, color: c.inkMuted),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () async {
                                    await ref
                                        .read(instanceRegistryProvider.notifier)
                                        .selectInstance(inst.id);
                                    await ref
                                        .read(authControllerProvider.notifier)
                                        .refresh();
                                    if (!context.mounted) return;
                                    final auth = ref.read(
                                      authControllerProvider,
                                    );
                                    context.go(
                                      auth.isAuthenticated
                                          ? '/schedule'
                                          : '/auth',
                                    );
                                  },
                                  child: Text(isActive ? '当前使用' : '切换'),
                                ),
                                IconButton(
                                  tooltip: '移除服务器',
                                  icon: Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: c.inkFaint,
                                  ),
                                  onPressed: () async {
                                    final ok = await showConfirmDialog(
                                      context: context,
                                      title: '确认移除服务器？',
                                      message:
                                          '将移除「${inst.displayLabel}」并清除该服务器的本地登录凭据与离线缓存。',
                                      confirmLabel: '确认移除',
                                      destructive: true,
                                    );
                                    if (!ok || !context.mounted) return;
                                    await ref
                                        .read(instanceRegistryProvider.notifier)
                                        .removeInstance(inst.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CapabilitiesPreviewCard extends StatelessWidget {
  const _CapabilitiesPreviewCard({required this.caps});

  final Capabilities caps;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final siteName = caps.site?.siteName.trim().isNotEmpty == true
        ? caps.site!.siteName
        : 'OnCue';
    final regLabel = switch (caps.registrationMode) {
      'invite_only' => '仅邀请注册',
      'closed' => '已关闭注册',
      _ => '开放注册',
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.brandSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.brandBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_outlined, size: 16, color: c.brand),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$siteName · v${caps.serverVersion}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  caps.initialized ? '已初始化' : '待初始化管理员',
                  style: TextStyle(fontSize: 10, color: c.brand),
                ),
              ),
            ],
          ),
          if (caps.site?.siteSubtitle.isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(
              caps.site!.siteSubtitle,
              style: TextStyle(fontSize: 11, color: c.inkSec),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _MiniChip(label: regLabel),
              _MiniChip(label: '附件上限 ${formatBytes(caps.maxAttachmentBytes)}'),
              _MiniChip(label: caps.blobBackend == 's3' ? '对象存储' : '本地存储'),
              _MiniChip(
                label: caps.llmConfigured ? 'AI 模型已配置' : '基础模式（未配置 AI）',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.hair),
      ),
      child: Text(
        label,
        style: OnCueTextStyles.monoNum(
          TextStyle(fontSize: 11, color: c.inkSec),
        ),
      ),
    );
  }
}
