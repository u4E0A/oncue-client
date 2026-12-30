import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/text_width.dart';
import '../../core/widgets/widgets.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';

class InitiateRebalanceDialog extends ConsumerStatefulWidget {
  const InitiateRebalanceDialog({
    super.key,
    required this.scopeId,
    required this.scopeName,
    required this.members,
    required this.currentUserId,
  });

  final String scopeId;
  final String scopeName;
  final List<ScopeMember> members;
  final String currentUserId;

  @override
  ConsumerState<InitiateRebalanceDialog> createState() =>
      _InitiateRebalanceDialogState();
}

class _InitiateRebalanceDialogState
    extends ConsumerState<InitiateRebalanceDialog> {
  final _titleCtrl = TextEditingController();
  final _checklistCtrl = TextEditingController();
  late List<ScopeMember> _candidates;
  late String _targetUserId;
  late DateTime _startLocal;
  int _duration = 60;
  String? _error;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _candidates = widget.members
        .where(
          (m) =>
              m.status == MemberStatus.active &&
              m.userId != widget.currentUserId,
        )
        .toList();
    _targetUserId = _candidates.isNotEmpty ? _candidates.first.userId : '';
    _startLocal = DateTime.now().add(const Duration(hours: 2));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _checklistCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final title = _titleCtrl.text.trim();
    if (_targetUserId.isEmpty || title.isEmpty) {
      setState(() => _error = l10n.rebalanceMissingFields);
      return;
    }
    if (visualWidth(title) > kMaxTitleVisualUnits) {
      setState(() => _error = l10n.qcTitleTooLong(kMaxTitleVisualUnits));
      return;
    }
    final checklist = _checklistCtrl.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (checklist.length > kMaxChecklistItems ||
        checklist.any((l) => visualWidth(l) > kMaxChecklistItemVisualUnits)) {
      setState(() => _error = l10n.negCounterChecklistErr);
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await api.initiateRebalance(
        targetUserId: _targetUserId,
        teamBScopeId: widget.scopeId,
        teamBTitle: title,
        teamBChecklist: checklist,
        teamBStartAt: _startLocal,
        teamBDurationMinutes: _duration,
      );
      if (!mounted) return;
      invalidateWorkspaceData(ref);
      Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    final locale = context.appLocale;
    return AlertDialog(
      title: Text(l10n.rebalanceDialogTitle),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.rebalanceDialogDesc(widget.scopeName),
                style: OnCueTextStyles.bodyMuted(c),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _targetUserId.isEmpty ? null : _targetUserId,
                decoration: InputDecoration(labelText: l10n.rebalanceMemberLabel),
                items: [
                  for (final m in _candidates)
                    DropdownMenuItem(
                      value: m.userId,
                      child: Text(m.displayName),
                    ),
                ],
                onChanged: _submitting
                    ? null
                    : (v) {
                        if (v != null) setState(() => _targetUserId = v);
                      },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                enabled: !_submitting,
                maxLength: 30,
                decoration: InputDecoration(
                  labelText: l10n.rebalanceTitleLabel,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _submitting
                        ? null
                        : () async {
                            final now = DateTime.now();
                            final picked = await pickLocalDateTime(
                              context,
                              initial: _startLocal,
                              firstDate: now.subtract(const Duration(days: 1)),
                              lastDate: now.add(const Duration(days: 365)),
                            );
                            if (picked != null && mounted) {
                              setState(() => _startLocal = picked);
                            }
                          },
                    icon: const Icon(Icons.calendar_today_outlined, size: 14),
                    label: Text(
                      formatShortDateTime(
                        _startLocal,
                        locale: locale,
                        l10n: l10n,
                      ),
                    ),
                  ),
                  DropdownButton<int>(
                    value: _duration,
                    items: [
                      for (final m in kTaskDurationPresets)
                        DropdownMenuItem(
                          value: m,
                          child: Text(formatDurationPreset(m, l10n)),
                        ),
                    ],
                    onChanged: _submitting
                        ? null
                        : (v) {
                            if (v != null) setState(() => _duration = v);
                          },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _checklistCtrl,
                enabled: !_submitting,
                maxLines: 3,
                minLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.fieldChecklist,
                  isDense: true,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(fontSize: 12, color: c.danger)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _submitting || _targetUserId.isEmpty ? null : _submit,
          child: Text(l10n.rebalanceSubmitBtn),
        ),
      ],
    );
  }
}
