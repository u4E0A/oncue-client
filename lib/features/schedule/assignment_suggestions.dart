import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';

final _suggestions = FutureProvider.autoDispose
    .family<ScopeSuggestions, (String, String)>((ref, target) {
      return ref
          .watch(apiClientProvider)!
          .scopeSuggestions(target.$1, target.$2);
    });

class AssignmentSuggestions extends ConsumerStatefulWidget {
  const AssignmentSuggestions({
    super.key,
    required this.target,
    required this.title,
    required this.onApply,
    required this.onSlot,
    required this.onMember,
  });

  final (String, String) target;
  final TextEditingController title;
  final ValueChanged<AssignmentSuggestion> onApply;
  final ValueChanged<DateTime> onSlot;
  final ValueChanged<String> onMember;

  @override
  ConsumerState<AssignmentSuggestions> createState() =>
      _AssignmentSuggestionsState();
}

class _AssignmentSuggestionsState extends ConsumerState<AssignmentSuggestions> {
  bool _loading = false;
  List<AssignmentSuggestion>? _ai;
  String? _error;
  bool _expanded = false;
  bool _expandedInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_expandedInitialized) {
      _expanded = OnCueTextStyles.isDesktopLayout(context);
      _expandedInitialized = true;
    }
  }

  Future<void> _generate() async {
    final api = ref.read(apiClientProvider);
    if (api == null || _loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await api.suggestAssignments(
        widget.target.$1,
        widget.target.$2,
        widget.title.text.trim(),
      );
      if (mounted && api == ref.read(apiClientProvider)) {
        setState(() => _ai = items);
      }
    } catch (e) {
      if (!mounted) return;
      if (e is ApiProblemException && e.isStructuredLimitError) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      } else {
        setState(() => _error = formatLocalizedError(e, context.l10n));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l = context.l10n;
    final provider = _suggestions(widget.target);
    final state = ref.watch(provider);
    final data = state.valueOrNull;
    final ai = ref.watch(
      authControllerProvider.select(
        (s) =>
            (s.capabilities?.llmRoles['extraction'] ??
                    s.capabilities?.llmConfigured) ==
                true &&
            !s.isOfflineSession,
      ),
    );
    Widget group(String label, List<Widget> items) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: c.inkMuted)),
          ...items,
        ],
      ),
    );
    Widget chip(
      String text,
      VoidCallback pressed, {
      String? tooltip,
      bool active = false,
    }) => ActionChip(
      label: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: active ? c.brand : c.ink),
      ),
      backgroundColor: active ? c.brandSoft : c.surface,
      tooltip: tooltip,
      onPressed: pressed,
    );
    String when(DateTime d) =>
        formatShortDateTime(d, locale: context.appLocale, l10n: l);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.hair),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: const ValueKey('toggle-suggestions'),
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Icon(
                            _expanded ? Icons.expand_less : Icons.expand_more,
                            size: 17,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              l.assignHelp,
                              style: TextStyle(fontSize: 13, color: c.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (ai)
                  TextButton.icon(
                    key: const ValueKey('generate-task-suggestions'),
                    onPressed: _loading
                        ? null
                        : () {
                            setState(() => _expanded = true);
                            _generate();
                          },
                    icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                    label: Text(l.draftSuggestions),
                  ),
              ],
            ),
            if (_expanded) ...[
              if (state.isLoading || _loading)
                const LinearProgressIndicator(minHeight: 2),
              if (state.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(provider),
                  child: Text(l.assignRetry),
                ),
              if (_error != null)
                Text(_error!, style: TextStyle(color: c.danger, fontSize: 12)),
              if (data != null) ...[
                if (data.loads.length > 1)
                  group(l.assignLoad, [
                    for (final m in data.loads)
                      chip(
                        '${m.name} · ${m.count}',
                        () => widget.onMember(m.id),
                        active: m.id == widget.target.$2,
                      ),
                  ]),
                if (data.slots.isNotEmpty)
                  group(l.assignSlots, [
                    for (final s in data.slots)
                      chip(
                        when(s.start),
                        () => widget.onSlot(s.start),
                        tooltip: '${when(s.start)} – ${when(s.end)}',
                      ),
                  ]),
              ],
              for (final tasks in [data?.tasks, if (ai) _ai])
                if (tasks != null && tasks.isNotEmpty)
                  group(tasks == _ai ? l.draftSuggestions : l.assignTemplates, [
                    for (final item in tasks)
                      chip(
                        item.title,
                        () => widget.onApply(item),
                        tooltip: [
                          if (item.description.isNotEmpty) item.description,
                          ?item.assigneeName,
                          if (item.dueAt != null) when(item.dueAt!),
                          l.commonMinutesShort(item.duration),
                        ].join(' · '),
                      ),
                  ]),
              if (_ai?.isEmpty == true) Text(l.draftEmpty),
            ],
          ],
        ),
      ),
    );
  }
}
