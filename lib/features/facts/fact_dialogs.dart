import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    final label = _labelCtrl.text.trim();
    final value = _valueCtrl.text.trim();
    final definition = _defCtrl.text.trim().isNotEmpty
        ? _defCtrl.text.trim()
        : label;
    if (label.isEmpty || label.length > 40) {
      setState(() => _dialogError = '名称不能为空且不超过 40 字');
      return;
    }
    if (value.isEmpty || value.length > 4000) {
      setState(() => _dialogError = '内容不能为空且不超过 4000 字');
      return;
    }
    if (definition.length > 240) {
      setState(() => _dialogError = '说明不可超过 240 字');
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
          _dialogError = e.userMessage;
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
    return AlertDialog(
      title: const Text('新增项目资料'),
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
                decoration: const InputDecoration(labelText: '所属工作区'),
                items: widget.scopes
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.scopeId,
                        child: Text(
                          s.effectiveTier == 'PERSONAL' ? '个人空间（仅自己）' : s.name,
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
                decoration: const InputDecoration(
                  labelText: '名称',
                  hintText: '例如：沙龙场地 / 预算上限',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _valueCtrl,
                maxLength: 4000,
                maxLines: 3,
                minLines: 1,
                onChanged: (_) => _clearError(),
                decoration: const InputDecoration(
                  labelText: '内容',
                  hintText: '例如：漕河泾 3 楼路演厅',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _defCtrl,
                maxLength: 240,
                onChanged: (_) => _clearError(),
                decoration: const InputDecoration(
                  labelText: '说明',
                  hintText: '例如：含投影与 60 人坐席',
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
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? '保存中…' : '保存条目'),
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
  late final TextEditingController _valCtrl;
  late final TextEditingController _defCtrl;
  String _mode = 'value_only';
  String? _dialogError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _valCtrl = TextEditingController(text: widget.fact.value);
    _defCtrl = TextEditingController(text: widget.fact.definition);
  }

  @override
  void dispose() {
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
    final nextValue = _valCtrl.text.trim();
    final nextDef = _defCtrl.text.trim();
    if (nextValue.isEmpty || nextValue.length > 4000) {
      setState(() => _dialogError = '内容不能为空且不超过 4000 字');
      return;
    }
    if (_mode == 'semantic_definition' &&
        (nextDef.isEmpty || nextDef.length > 240)) {
      setState(() => _dialogError = '说明不能为空且不超过 240 字');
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
        value: nextValue,
        definition: _mode == 'semantic_definition' ? nextDef : null,
        expectedVersion: widget.fact.version,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _dialogError = e.userMessage;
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
    return AlertDialog(
      title: Text('更新「${widget.fact.label}」'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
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
                    '修改说明后，关联任务将显示核对提示',
                    style: TextStyle(fontSize: 11, color: c.warn),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _valCtrl,
                maxLength: 4000,
                maxLines: 3,
                minLines: 1,
                onChanged: (_) => _clearError(),
                decoration: const InputDecoration(labelText: '内容'),
              ),
              if (_mode == 'semantic_definition') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _defCtrl,
                  maxLength: 240,
                  maxLines: 2,
                  onChanged: (_) => _clearError(),
                  decoration: const InputDecoration(labelText: '说明'),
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
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? '保存中…' : '保存更新'),
        ),
      ],
    );
  }
}
