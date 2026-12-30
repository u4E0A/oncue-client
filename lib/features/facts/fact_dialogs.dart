import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../workspace/api_error_feedback.dart';

/// Dialog for creating a new Project Fact (`CanonicalFact`) inside a scope.
class CreateFactDialog extends ConsumerStatefulWidget {
  const CreateFactDialog({super.key, required this.scopes});

  final List<Scope> scopes;

  @override
  ConsumerState<CreateFactDialog> createState() => _CreateFactDialogState();
}

class _CreateFactDialogState extends ConsumerState<CreateFactDialog> {
  final _labelCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();
  final _defCtrl = TextEditingController();
  late String _selectedScopeId;
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedScopeId = widget.scopes.first.scopeId;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _valueCtrl.dispose();
    _defCtrl.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_dialogError != null) {
      setState(() => _dialogError = null);
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final label = _labelCtrl.text.trim();
    final value = _valueCtrl.text.trim();
    final definition = _defCtrl.text.trim().isNotEmpty
        ? _defCtrl.text.trim()
        : label;
    if (label.isEmpty || label.length > 40) {
      setState(() => _dialogError = l10n.factErrLabel);
      return;
    }
    if (value.isEmpty || value.length > 4000) {
      setState(() => _dialogError = l10n.factErrValue);
      return;
    }
    if (definition.length > 240) {
      setState(() => _dialogError = l10n.factErrDef);
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await api.createFact(
        _selectedScopeId,
        label: label,
        definition: definition,
        value: value,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _dialogError = localizeApiProblem(e, context.l10n);
        });
        if (e.isStructuredLimitError) {
          await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.factCreateTitle),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedScopeId,
                decoration: InputDecoration(labelText: l10n.factScopeLabel),
                items: widget.scopes
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.scopeId,
                        child: Text(
                          s.effectiveTier == 'PERSONAL'
                              ? l10n.commonPersonalSpaceSelf
                              : s.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _saving
                    ? null
                    : (v) {
                        if (v != null) {
                          setState(() => _selectedScopeId = v);
                        }
                      },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _labelCtrl,
                maxLength: 40,
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(
                  labelText: l10n.factLabelField,
                  hintText: l10n.factLabelHint,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _valueCtrl,
                maxLength: 4000,
                maxLines: 3,
                minLines: 1,
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(
                  labelText: l10n.factValueField,
                  hintText: l10n.factValueHint,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _defCtrl,
                maxLength: 240,
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(
                  labelText: l10n.factDefField,
                  hintText: l10n.factDefHint,
                ),
              ),
              if (_dialogError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _dialogError!,
                  style: TextStyle(fontSize: 12, color: c.danger),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? l10n.commonSaving : l10n.factSaveEntryBtn),
        ),
      ],
    );
  }
}

/// Dialog for updating an existing [CanonicalFact]'s value or semantic definition.
class EditFactDialog extends ConsumerStatefulWidget {
  const EditFactDialog({super.key, required this.fact});

  final CanonicalFact fact;

  @override
  ConsumerState<EditFactDialog> createState() => _EditFactDialogState();
}

class _EditFactDialogState extends ConsumerState<EditFactDialog> {
  late final TextEditingController _labelCtrl;
  late final TextEditingController _valCtrl;
  late final TextEditingController _defCtrl;
  String _mode = 'value_only';
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.fact.label);
    _valCtrl = TextEditingController(text: widget.fact.value);
    _defCtrl = TextEditingController(text: widget.fact.definition);
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _valCtrl.dispose();
    _defCtrl.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_dialogError != null) {
      setState(() => _dialogError = null);
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final nextLabel = _labelCtrl.text.trim();
    final nextValue = _valCtrl.text.trim();
    final nextDef = _defCtrl.text.trim();
    if (nextLabel.isEmpty || nextLabel.length > 40) {
      setState(() => _dialogError = l10n.factErrLabel);
      return;
    }
    if (nextValue.isEmpty || nextValue.length > 4000) {
      setState(() => _dialogError = l10n.factErrValue);
      return;
    }
    if (_mode == 'semantic_definition' &&
        (nextDef.isEmpty || nextDef.length > 240)) {
      setState(() => _dialogError = l10n.factErrDefRequired);
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() {
      _saving = true;
      _dialogError = null;
    });
    try {
      await api.updateFact(
        widget.fact.factId,
        updateMode: _mode,
        label: nextLabel != widget.fact.label ? nextLabel : null,
        value: nextValue,
        definition: _mode == 'semantic_definition' ? nextDef : null,
        expectedVersion: widget.fact.version,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _dialogError = localizeApiProblem(e, context.l10n);
        });
        if (e.isStructuredLimitError) {
          await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.factUpdateTitle(widget.fact.label)),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'value_only',
                    label: Text(
                      l10n.factModeValueOnly,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: 'semantic_definition',
                    label: Text(
                      l10n.factModeSemantic,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: _saving
                    ? null
                    : (s) => setState(() => _mode = s.first),
              ),
              if (_mode == 'semantic_definition') ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.warnSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l10n.factSemanticWarn,
                    style: TextStyle(fontSize: 11, color: c.warn),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _labelCtrl,
                maxLength: 40,
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(labelText: l10n.factLabelField),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _valCtrl,
                maxLength: 4000,
                maxLines: 3,
                minLines: 1,
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(labelText: l10n.factValueField),
              ),
              if (_mode == 'semantic_definition') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _defCtrl,
                  maxLength: 240,
                  maxLines: 2,
                  onChanged: (_) => _clearError(),
                  decoration: InputDecoration(labelText: l10n.factDefField),
                ),
              ],
              if (_dialogError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _dialogError!,
                  style: TextStyle(fontSize: 12, color: c.danger),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? l10n.commonSaving : l10n.factSaveUpdateBtn),
        ),
      ],
    );
  }
}
