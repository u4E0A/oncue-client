import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../billing/quota_limit_dialog.dart';
import '../workspace/shared_widgets.dart';
import '../workspace/workspace_providers.dart';

class FactsScreen extends ConsumerStatefulWidget {
  const FactsScreen({super.key});

  @override
  ConsumerState<FactsScreen> createState() => _FactsScreenState();
}

class _FactsScreenState extends ConsumerState<FactsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog(List<Scope> scopes) async {
    if (scopes.isEmpty) return;
    var selectedScopeId = scopes.first.scopeId;
    final labelCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    final defCtrl = TextEditingController();
    String? dialogError;
    var saving = false;

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          final c = ctx.oncueColors;
          return AlertDialog(
            title: const Text('新增项目资料'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedScopeId,
                    decoration: const InputDecoration(labelText: '所属工作区'),
                    items: scopes
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.scopeId,
                            child: Text(
                              s.effectiveTier == 'PERSONAL'
                                  ? '个人空间（仅自己）'
                                  : s.name,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: saving
                        ? null
                        : (v) {
                            if (v != null) {
                              setStateDialog(() => selectedScopeId = v);
                            }
                          },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: labelCtrl,
                    maxLength: 40,
                    onChanged: (_) {
                      if (dialogError != null) {
                        setStateDialog(() => dialogError = null);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: '名称',
                      hintText: '例如：沙龙场地 / 预算上限',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: valueCtrl,
                    maxLength: 4000,
                    maxLines: 3,
                    minLines: 1,
                    onChanged: (_) {
                      if (dialogError != null) {
                        setStateDialog(() => dialogError = null);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: '内容',
                      hintText: '例如：漕河泾 3 楼路演厅',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: defCtrl,
                    maxLength: 240,
                    onChanged: (_) {
                      if (dialogError != null) {
                        setStateDialog(() => dialogError = null);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: '说明',
                      hintText: '例如：含投影与 60 人坐席',
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      dialogError!,
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.of(ctx).pop(false),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        final label = labelCtrl.text.trim();
                        final value = valueCtrl.text.trim();
                        final definition = defCtrl.text.trim().isNotEmpty
                            ? defCtrl.text.trim()
                            : label;
                        if (label.isEmpty || label.length > 40) {
                          setStateDialog(
                            () => dialogError = '名称不能为空且不超过 40 字',
                          );
                          return;
                        }
                        if (value.isEmpty || value.length > 4000) {
                          setStateDialog(
                            () => dialogError = '内容不能为空且不超过 4000 字',
                          );
                          return;
                        }
                        if (definition.length > 240) {
                          setStateDialog(
                            () => dialogError = '说明不可超过 240 字',
                          );
                          return;
                        }
                        final api = ref.read(apiClientProvider);
                        if (api == null) return;
                        setStateDialog(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await api.createFact(
                            selectedScopeId,
                            label: label,
                            definition: definition,
                            value: value,
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop(true);
                        } on ApiProblemException catch (e) {
                          if (ctx.mounted) {
                            setStateDialog(() {
                              saving = false;
                              dialogError = e.userMessage;
                            });
                            if (e.isStructuredLimitError) {
                              await showApiErrorOrQuotaDialog(
                                context: ctx,
                                ref: ref,
                                error: e,
                              );
                            }
                          }
                        } finally {
                          if (ctx.mounted) {
                            setStateDialog(() => saving = false);
                          }
                        }
                      },
                child: Text(saving ? '保存中…' : '保存条目'),
              ),
            ],
          );
        },
      ),
    );
    labelCtrl.dispose();
    valueCtrl.dispose();
    defCtrl.dispose();
    if (created == true) {
      invalidateWorkspaceData(ref);
    }
  }

  Future<void> _openEditDialog(CanonicalFact fact) async {
    var mode = 'value_only';
    final valCtrl = TextEditingController(text: fact.value);
    final defCtrl = TextEditingController(text: fact.definition);
    String? dialogError;
    var saving = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          final c = ctx.oncueColors;
          return AlertDialog(
            title: Text('更新「${fact.label}」'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'value_only', label: Text('仅更新内容')),
                      ButtonSegment(
                        value: 'semantic_definition',
                        label: Text('修改说明（通知核对）'),
                      ),
                    ],
                    selected: {mode},
                    onSelectionChanged: saving
                        ? null
                        : (s) => setStateDialog(() => mode = s.first),
                  ),
                  if (mode == 'semantic_definition') ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.warnSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '修改说明后，关联任务将显示核对提示',
                        style: TextStyle(fontSize: 11, color: c.warn),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: valCtrl,
                    maxLength: 4000,
                    maxLines: 3,
                    minLines: 1,
                    onChanged: (_) {
                      if (dialogError != null) {
                        setStateDialog(() => dialogError = null);
                      }
                    },
                    decoration: const InputDecoration(labelText: '内容'),
                  ),
                  if (mode == 'semantic_definition') ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: defCtrl,
                      maxLength: 240,
                      maxLines: 2,
                      onChanged: (_) {
                        if (dialogError != null) {
                          setStateDialog(() => dialogError = null);
                        }
                      },
                      decoration: const InputDecoration(labelText: '说明'),
                    ),
                  ],
                  if (dialogError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      dialogError!,
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.of(ctx).pop(false),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        final nextValue = valCtrl.text.trim();
                        final nextDef = defCtrl.text.trim();
                        if (nextValue.isEmpty || nextValue.length > 4000) {
                          setStateDialog(
                            () => dialogError = '内容不能为空且不超过 4000 字',
                          );
                          return;
                        }
                        if (mode == 'semantic_definition' &&
                            (nextDef.isEmpty || nextDef.length > 240)) {
                          setStateDialog(
                            () => dialogError = '说明不能为空且不超过 240 字',
                          );
                          return;
                        }
                        final api = ref.read(apiClientProvider);
                        if (api == null) return;
                        setStateDialog(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await api.updateFact(
                            fact.factId,
                            updateMode: mode,
                            value: nextValue,
                            definition: mode == 'semantic_definition'
                                ? nextDef
                                : null,
                            expectedVersion: fact.version,
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop(true);
                        } on ApiProblemException catch (e) {
                          if (ctx.mounted) {
                            setStateDialog(() {
                              saving = false;
                              dialogError = e.userMessage;
                            });
                            if (e.isStructuredLimitError) {
                              await showApiErrorOrQuotaDialog(
                                context: ctx,
                                ref: ref,
                                error: e,
                              );
                            }
                          }
                        } finally {
                          if (ctx.mounted) {
                            setStateDialog(() => saving = false);
                          }
                        }
                      },
                child: Text(saving ? '保存中…' : '保存更新'),
              ),
            ],
          );
        },
      ),
    );
    valCtrl.dispose();
    defCtrl.dispose();
    if (saved == true) {
      invalidateWorkspaceData(ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final factsAsync = ref.watch(myFactsProvider);
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: factsAsync.hasValue &&
              !factsAsync.value!.isFromOfflineCache &&
              scopes.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _openCreateDialog(scopes),
              icon: const Icon(Icons.add),
              label: const Text('新增资料'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async {
          invalidateWorkspaceData(ref);
          await ref.read(myFactsProvider.future);
        },
        child: factsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorRetryCard(
                message: formatFriendlyError(
                  err,
                  fallback: '加载项目资料失败，请稍后重试',
                ),
                onRetry: () => ref.invalidate(myFactsProvider),
              ),
            ),
          ),
          data: (cached) {
            final isReadOnly = cached.isFromOfflineCache;
            final q = _query.trim().toLowerCase();
            final filtered = q.isEmpty
                ? cached.data
                : cached.data
                      .where(
                        (f) =>
                            f.label.toLowerCase().contains(q) ||
                            f.value.toLowerCase().contains(q) ||
                            f.definition.toLowerCase().contains(q),
                      )
                      .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
              children: [
                OnCueContentContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isReadOnly)
                        OfflineCacheBanner(
                          cachedAt: cached.cachedAt,
                          onRetry: () => invalidateWorkspaceData(ref),
                        ),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: const InputDecoration(
                          hintText: '搜索名称、内容或说明…',
                          prefixIcon: Icon(Icons.search, size: 18),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        EmptyStateCard(
                          icon: Icons.menu_book_outlined,
                          title: cached.data.isEmpty ? '暂无项目资料' : '未找到匹配资料',
                          subtitle: cached.data.isEmpty
                              ? '把易变的场地、名额或预算记在这里，引用该资料的任务将自动保持同步。'
                              : '请更换关键词重试。',
                        )
                      else
                        ...filtered.map((fact) {
                          final sc = scopesById[fact.scopeId];
                          final scopeLabel = sc?.effectiveTier == 'PERSONAL'
                              ? '个人空间'
                              : (sc?.name ?? fact.scopeId);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              scopeLabel,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: c.inkMuted,
                                              ),
                                            ),
                                            Text(
                                              fact.label,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: c.ink,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: c.surfaceSubtle,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          'v${fact.version} · sem v${fact.semanticVersion}',
                                          style: OnCueTextStyles.monoNum(
                                            TextStyle(
                                              fontSize: 10,
                                              color: c.inkSec,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (fact.referenceCount != null) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: c.brandSoft,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            '${fact.referenceCount} 引用',
                                            style: OnCueTextStyles.monoNum(
                                              TextStyle(
                                                fontSize: 10,
                                                color: c.brand,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      fact.value,
                                      style: OnCueTextStyles.monoNum(
                                        TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: c.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    fact.definition,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.inkMuted,
                                    ),
                                  ),
                                  if (!isReadOnly) ...[
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: OutlinedButton.icon(
                                        onPressed: () => _openEditDialog(fact),
                                        icon: const Icon(Icons.sync, size: 14),
                                        label: const Text('更新内容 / 修改说明'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
