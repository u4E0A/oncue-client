import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/workspace_providers.dart';
import 'setting_toggle.dart';
import 'settings_actions.dart';

class WorkspacePolicySections extends ConsumerStatefulWidget {
  const WorkspacePolicySections({
    super.key,
    required this.scope,
    required this.canManage,
    required this.offline,
  });
  final Scope scope;
  final bool canManage, offline;
  @override
  ConsumerState<WorkspacePolicySections> createState() => _PolicyState();
}

class _PolicyState extends ConsumerState<WorkspacePolicySections>
    with SettingsActions {
  final _name = TextEditingController(), _aliases = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    _aliases.dispose();
    super.dispose();
  }

  Future<void> _update({
    String? mode,
    bool? decline,
    bool? assign,
    bool? cancel,
  }) => runAction((api) async {
    await api.updateScope(
      widget.scope.scopeId,
      governanceMode: mode,
      allowSubordinateDirectDecline: decline,
      allowMemberAssignOthers: assign,
      allowSubordinateCancelSuperiorTask: cancel,
    );
    if (!mounted) return;
    invalidateWorkspaceData(ref);
    await ref.read(scopesProvider.future);
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.oncueColors;
    final policy = widget.scope.governance;
    final edit = widget.canManage && !widget.offline && !saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (policy != null)
          OnCueSectionCard(
            title: l.desktopGovHeading,
            subtitle: widget.canManage ? null : l.desktopGovReadonlyHint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l.desktopGovModeLabel,
                      style: OnCueTextStyles.bodyMuted(c),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: OnCueSegmented(
                        value: policy.mode,
                        enabled: edit,
                        onChanged: (v) => _update(
                          mode: v == ScopeGovernanceMode.flat
                              ? 'FLAT'
                              : 'HIERARCHICAL',
                        ),
                        options: [
                          OnCueSegmentedOption(
                            value: ScopeGovernanceMode.flat,
                            label: l.desktopGovModeFlat,
                          ),
                          OnCueSegmentedOption(
                            value: ScopeGovernanceMode.hierarchical,
                            label: l.desktopGovModeHierarchical,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),
                for (final (label, hint, value, change) in [
                  (
                    l.desktopGovDeclineLabel,
                    l.desktopGovDeclineHint,
                    policy.allowSubordinateDirectDecline,
                    (bool v) => _update(decline: v),
                  ),
                  (
                    l.desktopGovAssignLabel,
                    l.desktopGovAssignHint,
                    policy.allowMemberAssignOthers,
                    (bool v) => _update(assign: v),
                  ),
                  (
                    l.desktopGovCancelLabel,
                    l.desktopGovCancelHint,
                    policy.allowSubordinateCancelSuperiorTask,
                    (bool v) => _update(cancel: v),
                  ),
                ])
                  SettingToggle(
                    dense: true,
                    title: Text(label),
                    subtitle: Text(hint),
                    value: value,
                    onChanged: edit ? change : null,
                  ),
              ],
            ),
          ),
        if (widget.canManage && !widget.offline) ...[
          if (policy != null) const SizedBox(height: 12),
          OnCueSectionCard(
            title: l.desktopMembersAddShadowBtn,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 200,
                  child: TextField(
                    controller: _name,
                    enabled: edit,
                    maxLength: 40,
                    decoration: InputDecoration(
                      counterText: '',
                      labelText: l.desktopMembersShadowNamePlaceholder,
                    ),
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _aliases,
                    enabled: edit,
                    decoration: InputDecoration(
                      labelText: l.desktopMembersShadowAliasPlaceholder,
                    ),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: _name,
                  builder: (_, text, _) => OutlinedButton(
                    onPressed: !edit || text.text.trim().isEmpty
                        ? null
                        : () => runAction((api) async {
                            await api.addShadowMember(
                              widget.scope.scopeId,
                              _name.text.trim(),
                              _aliases.text
                                  .split(RegExp('[,，]'))
                                  .map((a) => a.trim())
                                  .where((a) => a.isNotEmpty)
                                  .toSet()
                                  .toList(),
                            );
                            if (!mounted) return;
                            _name.clear();
                            _aliases.clear();
                            invalidateWorkspaceData(ref);
                            showOnCueSnackBar(
                              this.context,
                              l.desktopMembersShadowAdded,
                            );
                          }),
                    child: Text(l.commonAdd),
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

final _linksProvider = FutureProvider.autoDispose
    .family<List<({String source, String target, String tier})>, String>((
      ref,
      id,
    ) async {
      final api = ref.watch(apiClientProvider);
      return api == null ? const [] : api.listScopeLinks(id);
    });

class WorkspaceLinkSection extends ConsumerStatefulWidget {
  const WorkspaceLinkSection({
    super.key,
    required this.scope,
    required this.canManage,
  });
  final Scope scope;
  final bool canManage;
  @override
  ConsumerState<WorkspaceLinkSection> createState() => _LinksState();
}

class _LinksState extends ConsumerState<WorkspaceLinkSection>
    with SettingsActions {
  String? _target;
  String _tier = 'SCOPED';
  final _title = TextEditingController();
  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.oncueColors;
    final id = widget.scope.scopeId;
    final teams = {
      for (final s in ref.watch(scopesByIdProvider).values)
        if (s.scopeId != id &&
            !s.scopeId.startsWith('personal/') &&
            s.effectiveTier != 'PERSONAL')
          s.scopeId: s.name,
    };
    final target = teams.containsKey(_target) ? _target : null;
    final tiers = {
      'SCOPED': l.desktopLinksTierScoped,
      'FEDERATED': l.desktopLinksTierFederated,
      'SHARED': l.desktopLinksTierShared,
    };
    final links = ref.watch(_linksProvider(id));
    return OnCueSectionCard(
      title: l.desktopLinksHeading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          links.when(
            loading: () => const LinearProgressIndicator(minHeight: 2),
            error: (_, _) => ErrorRetryCard(
              message: l.desktopLoadError,
              onRetry: () => ref.invalidate(_linksProvider(id)),
            ),
            data: (items) => Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (items.isEmpty)
                  Text(l.desktopEmpty, style: OnCueTextStyles.bodyMuted(c)),
                for (final item in items)
                  OnCueBadge(
                    label:
                        '${teams[item.source == id ? item.target : item.source] ?? l.commonUnknown} · ${tiers[item.tier] ?? l.commonUnknown}',
                    color: c.inkSec,
                    backgroundColor: c.surfaceSubtle,
                  ),
              ],
            ),
          ),
          if (widget.canManage) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(target),
                    isExpanded: true,
                    initialValue: target,
                    decoration: InputDecoration(
                      labelText: l.desktopLinksTargetLabel,
                      hintText: l.desktopLinksTargetPlaceholder,
                    ),
                    items: [
                      for (final team in teams.entries)
                        DropdownMenuItem(
                          value: team.key,
                          child: Text(
                            team.value,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: saving
                        ? null
                        : (v) => setState(() => _target = v),
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _tier,
                    decoration: InputDecoration(
                      labelText: l.desktopLinksVisibilityAria,
                    ),
                    items: [
                      for (final tier in tiers.entries)
                        DropdownMenuItem(
                          value: tier.key,
                          child: Text(
                            tier.value,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: saving
                        ? null
                        : (v) => setState(() => _tier = v ?? _tier),
                  ),
                ),
                OutlinedButton(
                  onPressed: target == null || saving
                      ? null
                      : () => runAction((api) async {
                          await api.setScopeLink(id, target, _tier);
                          if (!mounted) return;
                          ref.invalidate(_linksProvider(id));
                          invalidateWorkspaceData(ref);
                          showOnCueSnackBar(this.context, l.desktopLinksSaved);
                        }),
                  child: Text(l.desktopLinksSaveRule),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              l.desktopLinksBridgesHeading,
              style: OnCueTextStyles.sectionTitle(c),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 340,
                  child: TextField(
                    enabled: !saving,
                    controller: _title,
                    maxLength: 80,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: l.desktopLinksBridgePlaceholder,
                    ),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: _title,
                  builder: (_, text, _) => OutlinedButton(
                    onPressed: saving || text.text.trim().isEmpty
                        ? null
                        : () => runAction((api) async {
                            final bridge = await api.createBridge(
                              id,
                              text.text.trim(),
                            );
                            if (!mounted) return;
                            _title.clear();
                            await showOnce(
                              l.desktopLinksBridgesHeading,
                              l.desktopLinksBridgeSecretFmt(
                                bridge.id,
                                bridge.token,
                              ),
                            );
                          }),
                    child: Text(l.desktopLinksCreateBridge),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
