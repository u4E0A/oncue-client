import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/widgets/widgets.dart';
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

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final factsAsync = ref.watch(myFactsProvider);
    final scopes = ref.watch(scopesProvider).valueOrNull?.data ?? const [];
    final scopesById = {for (final s in scopes) s.scopeId: s};

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton:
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
                        decoration: InputDecoration(
                          hintText: l10n.factSearchHint,
                          prefixIcon: const Icon(Icons.search, size: 18),
                        ),
                      ),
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
                      else
                        ...filtered.map((fact) {
                          final sc = scopesById[fact.scopeId];
                          final scopeLabel = sc?.effectiveTier == 'PERSONAL'
                              ? l10n.commonPersonalSpace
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
                                            l10n.factRefCount(
                                              fact.referenceCount!,
                                            ),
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
                                        label: Text(l10n.factUpdateBtn),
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
