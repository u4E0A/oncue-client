import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../workspace/desktop_navigation.dart';
import '../workspace/workspace_providers.dart';
import 'fact_dialogs.dart';

class FactsScreen extends ConsumerStatefulWidget {
  const FactsScreen({super.key});

  @override
  ConsumerState<FactsScreen> createState() => _FactsScreenState();
}

class _FactsScreenState extends ConsumerState<FactsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  final _targetKey = GlobalKey();
  Object? _lastRequest;

  void _reveal(Object request) {
    if (identical(_lastRequest, request)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(factFocusProvider)?.request != request) return;
      final target = _targetKey.currentContext;
      if (target == null) return;
      _lastRequest = request;
      Scrollable.ensureVisible(target, alignment: 0.45);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog(List<Scope> scopes) async {
    if (scopes.isEmpty) return;
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => CreateFactDialog(scopes: scopes),
    );
    if (created == true && mounted) {
      invalidateWorkspaceData(ref);
    }
  }

  Future<void> _openEditDialog(CanonicalFact fact) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => EditFactDialog(fact: fact),
    );
    if (saved == true && mounted) {
      invalidateWorkspaceData(ref);
    }
  }

  Future<void> _openReferencesDialog(CanonicalFact fact) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final l10n = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (ctx) => FutureBuilder<List<TaskCard>>(
        future: api.listFactReferences(fact.factId),
        builder: (ctx, snap) {
          final c = ctx.oncueColors;
          Widget body;
          if (snap.connectionState == ConnectionState.waiting) {
            body = const SizedBox(
              height: 60,
              child: Center(child: CircularProgressIndicator()),
            );
          } else if (snap.hasError) {
            body = Text(
              formatLocalizedError(
                snap.error!,
                l10n,
                fallback: l10n.factRefsLoadFailed,
              ),
              style: TextStyle(fontSize: 12, color: c.danger),
            );
          } else {
            final tasks = snap.data ?? const <TaskCard>[];
            body = tasks.isEmpty
                ? Text(l10n.factRefsEmpty, style: OnCueTextStyles.bodyMuted(c))
                : SizedBox(
                    width: 420,
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final t in tasks)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(t.title),
                            subtitle: Text(
                              t.state.name.toUpperCase(),
                              style: TextStyle(fontSize: 11, color: c.inkMuted),
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              GoRouter.maybeOf(context)?.push(
                                '/tasks/${Uri.encodeComponent(t.taskId)}',
                              );
                            },
                          ),
                      ],
                    ),
                  );
          }
          return AlertDialog(
            title: Text(l10n.factRefsDialogTitle(fact.label)),
            content: body,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.commonConfirm),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final factsAsync = ref.watch(myFactsProvider);
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};

    final desktop = OnCueTextStyles.isDesktopLayout(context);
    final focus = ref.watch(factFocusProvider);
    ref.listen(factFocusProvider, (_, next) {
      if (next != null) {
        _searchCtrl.clear();
        _query = '';
      }
    });
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton:
          !desktop &&
              !ref.watch(authControllerProvider).isOfflineSession &&
              factsAsync.hasValue &&
              !factsAsync.value!.isFromOfflineCache &&
              scopes.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _openCreateDialog(scopes),
              icon: const Icon(Icons.add),
              label: Text(l10n.factAddBtn),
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
                message: formatLocalizedError(
                  err,
                  l10n,
                  fallback: l10n.factLoadFailed,
                ),
                onRetry: () => ref.invalidate(myFactsProvider),
              ),
            ),
          ),
          data: (cached) {
            final isReadOnly =
                cached.isFromOfflineCache ||
                ref.watch(
                  authControllerProvider.select((a) => a.isOfflineSession),
                );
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

            final search = TextField(
              controller: _searchCtrl,
              onChanged: (v) {
                ref.read(factFocusProvider.notifier).state = null;
                setState(() => _query = v);
              },
              decoration: InputDecoration(
                hintText: l10n.factSearchHint,
                prefixIcon: const Icon(Icons.search, size: 18),
              ),
            );
            Widget buildFact(CanonicalFact fact) {
              final selected = focus != null && focus.factId == fact.factId;
              if (selected) _reveal(focus.request);
              final sc = scopesById[fact.scopeId];
              final scopeLabel = sc?.effectiveTier == 'PERSONAL'
                  ? l10n.commonPersonalSpace
                  : (sc?.name ?? fact.scopeId);
              return Card(
                key: selected ? _targetKey : ValueKey(fact.factId),
                shape: selected
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: c.brand, width: 1.5),
                      )
                    : null,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  style: OnCueTextStyles.listTitle(c),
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
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              desktop
                                  ? 'v${fact.version}'
                                  : 'v${fact.version} · sem v${fact.semanticVersion}',
                              style: OnCueTextStyles.monoNum(
                                TextStyle(fontSize: 10, color: c.inkSec),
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
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                l10n.factRefCount(fact.referenceCount!),
                                style: OnCueTextStyles.monoNum(
                                  TextStyle(
                                    fontSize: 10,
                                    color: c.brand,
                                    fontWeight: OnCueTextStyles.emphasisWeight,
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
                              fontWeight: OnCueTextStyles.emphasisWeight,
                              color: c.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        fact.definition,
                        style: TextStyle(fontSize: 12, color: c.inkMuted),
                      ),
                      if (!isReadOnly) ...[
                        if (desktop) const Divider(height: 18),
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            TextButton.icon(
                              onPressed: () => _openReferencesDialog(fact),
                              icon: const Icon(Icons.link, size: 14),
                              label: Text(l10n.factRefsBtn),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _openEditDialog(fact),
                              icon: const Icon(Icons.sync, size: 14),
                              label: Text(l10n.factUpdateBtn),
                            ),
                          ],
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => _openReferencesDialog(fact),
                            icon: const Icon(Icons.link, size: 14),
                            label: Text(l10n.factRefsBtn),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }

            return ListView(
              padding: desktop
                  ? const EdgeInsets.fromLTRB(24, 18, 24, 32)
                  : const EdgeInsets.fromLTRB(16, 14, 16, 88),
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
                      if (desktop)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 384,
                                ),
                                child: search,
                              ),
                            ),
                            if (!isReadOnly && scopes.isNotEmpty) ...[
                              const SizedBox(width: 12),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.ink,
                                  foregroundColor: c.surface,
                                ),
                                icon: const Icon(Icons.add, size: 15),
                                label: Text(l10n.factAddBtn),
                                onPressed: () => _openCreateDialog(scopes),
                              ),
                            ],
                          ],
                        )
                      else
                        search,
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        EmptyStateCard(
                          icon: Icons.menu_book_outlined,
                          title: cached.data.isEmpty
                              ? l10n.factEmptyTitle
                              : l10n.factEmptySearchTitle,
                          subtitle: cached.data.isEmpty
                              ? l10n.factEmptySubtitle
                              : l10n.factEmptySearchSubtitle,
                        )
                      else if (desktop)
                        LayoutBuilder(
                          builder: (context, box) {
                            final pairs =
                                box.maxWidth >= 680 &&
                                MediaQuery.textScalerOf(context).scale(12) <=
                                    16;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (
                                  int i = 0;
                                  i < filtered.length;
                                  i += pairs ? 2 : 1
                                )
                                  if (pairs)
                                    IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: buildFact(filtered[i]),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: i + 1 < filtered.length
                                                ? buildFact(filtered[i + 1])
                                                : const SizedBox.shrink(),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    buildFact(filtered[i]),
                              ],
                            );
                          },
                        )
                      else
                        ...filtered.map(buildFact),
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
