import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import 'settings_actions.dart';

final _modelProvider = FutureProvider.autoDispose<ModelConnection?>((ref) async {
  final api = ref.watch(apiClientProvider);
  if (api == null) return null;
  return api.modelConnection();
});

class AiServiceSettings extends ConsumerWidget {
  const AiServiceSettings({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.oncueColors;
    final auth = ref.watch(authControllerProvider);
    final caps = auth.capabilities;
    final billing = ref.watch(isBillingEnabledProvider);
    return ref
        .watch(_modelProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: ErrorRetryCard(
              message: l.desktopLoadError,
              onRetry: () => ref.invalidate(_modelProvider),
            ),
          ),
          data: (config) {
            if (config == null) {
              return const SizedBox.shrink();
            }
            final custom = config.source == 'user_byok';
            final label = config.configured
                ? (custom ? l.desktopAiBadgeByok : l.desktopAiBadgeManaged)
                : l.desktopAiBadgeUnconfigured;
            final quota = config.quota ?? caps?.aiQuota;
            final metered = billing && caps?.quotaEnforcementEnabled == true;
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 14),
              children: [
                OnCueSectionCard(
                  title: metered ? l.desktopAIQuota : l.desktopAI,
                  subtitle: l.desktopAiSubtitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l.desktopAiConnectionMode),
                          OnCueBadge(
                            label: label,
                            color: config.configured ? c.ready : c.inkMuted,
                            backgroundColor: config.configured
                                ? c.readySoft
                                : c.surfaceSubtle,
                          ),
                          if (metered && quota != null) ...[
                            Text(
                              '${l.desktopAiCurrentPlan} · ${quota.planName ?? l.billingDefaultPlan}',
                            ),
                            Text(l.desktopAiQuotaHeading),
                            Text(
                              quota.dailyLimit == null
                                  ? l.commonUnlimited
                                  : l.desktopAiQuotaUsed(
                                      quota.dailyLimit!,
                                      quota.usedToday,
                                    ),
                            ),
                            if (quota.remainingToday != null)
                              Text(
                                l.desktopAiQuotaRemaining(
                                  quota.remainingToday!,
                                ),
                              ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l.desktopAiQuickAddHint,
                        style: OnCueTextStyles.bodyMuted(c),
                      ),
                    ],
                  ),
                ),
                if (config.allowPersonal) ...[
                  const SizedBox(height: 12),
                  _ModelEditor(key: ValueKey(config), config: config),
                ],
              ],
            );
          },
        );
  }
}

class _ModelEditor extends ConsumerStatefulWidget {
  const _ModelEditor({super.key, required this.config});
  final ModelConnection config;
  @override
  ConsumerState<_ModelEditor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_ModelEditor> with SettingsActions {
  late final _url = TextEditingController(text: widget.config.url);
  late final _model = TextEditingController(text: widget.config.model);
  late final _planning = TextEditingController(text: widget.config.planning);
  late final _negotiation = TextEditingController(
    text: widget.config.negotiation,
  );
  final _key = TextEditingController();
  List<String> _models = const [];
  String? _result;
  @override
  void dispose() {
    for (final controller in [_url, _model, _planning, _negotiation, _key]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _reload(String message) async {
    if (!mounted) return;
    _key.clear();
    _result = null;
    showOnCueSnackBar(context, message);
    ref.invalidate(_modelProvider);
    await ref.read(authControllerProvider.notifier).refreshCapabilitiesOnly();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.oncueColors;
    Widget field(
      String label,
      TextEditingController ctrl, {
      bool key = false,
      bool model = false,
    }) => TextField(
      enabled: !saving,
      controller: ctrl,
      obscureText: key,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: (_) => setState(() {
        _result = null;
        if (!model) _models = const [];
      }),
      decoration: InputDecoration(
        labelText: label,
        hintText: key && widget.config.hasKey
            ? l.desktopAiApiKeyPlaceholderSaved
            : null,
        suffixIcon: !model || _models.isEmpty
            ? null
            : PopupMenuButton<String>(
                icon: const Icon(Icons.expand_more, size: 16),
                onSelected: (id) => setState(() {
                  ctrl.text = id;
                  _result = null;
                }),
                itemBuilder: (_) => [
                  for (final id in _models)
                    PopupMenuItem(value: id, child: Text(id)),
                ],
              ),
      ),
    );
    final url = Uri.tryParse(_url.text.trim());
    final valid =
        url != null &&
        {'https', 'http'}.contains(url.scheme) &&
        url.host.isNotEmpty &&
        url.userInfo.isEmpty;
    return OnCueSectionCard(
      title: l.desktopAiByokTitle,
      subtitle: l.desktopAiByokDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field(l.desktopAiUrlLabel, _url),
          const SizedBox(height: 12),
          field(l.desktopKey, _key, key: true),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (name, ctrl) in [
                (l.desktopModel, _model),
                (l.desktopPlanningModel, _planning),
                (l.desktopNegotiationModel, _negotiation),
              ])
                SizedBox(width: 280, child: field(name, ctrl, model: true)),
            ],
          ),
          if (_result != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_result!, style: OnCueTextStyles.bodyMuted(c)),
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.end,
            children: [
              if (widget.config.source == 'user_byok')
                TextButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (await showConfirmDialog(
                            context: context,
                            title: l.desktopAiResetDefault,
                            message: l.desktopResetConfirm,
                            confirmLabel: l.desktopAiResetDefault,
                            destructive: true,
                          )) {
                            await runAction((api) async {
                              await api.resetModelConnection();
                              await _reload(l.desktopAiResetDone);
                            });
                          }
                        },
                  child: Text(l.desktopAiResetDefault),
                ),
              OutlinedButton.icon(
                onPressed: saving || !valid
                    ? null
                    : () => runAction((api) async {
                        _models = await api.listModels(
                          url: _url.text.trim(),
                          key: _key.text.trim(),
                        );
                        _result = _models.isEmpty ? l.desktopEmpty : null;
                      }),
                icon: const Icon(Icons.refresh, size: 15),
                label: Text(l.desktopFetchModels),
              ),
              OutlinedButton(
                onPressed: saving || !valid
                    ? null
                    : () => runAction((api) async {
                        final response = await api.testModel(
                          url: _url.text.trim(),
                          key: _key.text.trim(),
                          model: _model.text.trim(),
                        );
                        _result = response.ok
                            ? l.desktopConnected(
                                response.latency,
                                response.model,
                              )
                            : l.desktopAiTestFailed;
                      }),
                child: Text(l.desktopAiTestBtn),
              ),
              FilledButton(
                onPressed: saving || !valid || _model.text.trim().isEmpty
                    ? null
                    : () => runAction((api) async {
                        await api.saveModelConnection(
                          url: _url.text.trim(),
                          model: _model.text.trim(),
                          key: _key.text.trim(),
                          planning: _planning.text.trim(),
                          negotiation: _negotiation.text.trim(),
                        );
                        await _reload(l.desktopAiSaved);
                      }),
                child: Text(saving ? l.commonSaving : l.desktopAiSaveBtn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
