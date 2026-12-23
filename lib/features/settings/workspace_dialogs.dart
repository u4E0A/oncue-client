import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/theme/oncue_theme.dart';

const List<String> kScopeAccentPresets = <String>[
  '#0E7490',
  '#2563EB',
  '#16A34A',
  '#D97706',
  '#DC2626',
  '#7C3AED',
];

/// Dialog for creating or editing a team workspace (`Scope`) name and accent.
class WorkspaceEditorDialog extends StatefulWidget {
  const WorkspaceEditorDialog({
    super.key,
    required this.title,
    required this.nameKey,
    required this.submitKey,
    required this.submitLabel,
    this.initialName = '',
    this.initialColor,
    this.hintText,
  });

  final String title;
  final Key nameKey;
  final Key submitKey;
  final String submitLabel;
  final String initialName;
  final String? initialColor;
  final String? hintText;

  @override
  State<WorkspaceEditorDialog> createState() => _WorkspaceEditorDialogState();
}

class _WorkspaceEditorDialogState extends State<WorkspaceEditorDialog> {
  late final TextEditingController _nameCtrl;
  late String _selectedColor;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _selectedColor = widget.initialColor ?? kScopeAccentPresets.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = context.l10n.wsNameEmpty);
      return;
    }
    Navigator.of(context).pop((name, _selectedColor));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: widget.nameKey,
                controller: _nameCtrl,
                autofocus: true,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: l10n.wsNameLabel,
                  hintText: widget.hintText,
                  counterText: '',
                ),
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                onSubmitted: (_) => _submit(),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 6),
                Text(
                  _errorText!,
                  style: TextStyle(fontSize: 12, color: c.danger),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                l10n.wsAccentLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kScopeAccentPresets.map((hex) {
                  final active =
                      _selectedColor.toLowerCase() == hex.toLowerCase();
                  return InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => setState(() => _selectedColor = hex),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: parseHexColor(hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active ? Colors.white : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: parseHexColor(hex)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: widget.submitKey,
          onPressed: _submit,
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

/// Dialog for previewing and accepting a workspace invitation code.
class JoinByInviteDialog extends StatefulWidget {
  const JoinByInviteDialog({super.key, required this.api});

  final OnCueApiClient api;

  @override
  State<JoinByInviteDialog> createState() => _JoinByInviteDialogState();
}

class _JoinByInviteDialogState extends State<JoinByInviteDialog> {
  final _codeCtrl = TextEditingController();
  InvitePreview? _preview;
  String? _errMsg;
  bool _loadingPreview = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final raw = _codeCtrl.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      _loadingPreview = true;
      _errMsg = null;
    });
    try {
      final res = await widget.api.previewInvite(raw);
      if (mounted) {
        setState(() => _preview = res);
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        setState(() {
          _preview = null;
          _errMsg = localizeApiProblem(e, context.l10n);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loadingPreview = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.oncueColors;
    return AlertDialog(
      title: Text(l10n.wsJoinDialogTitle),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('join-invite-code-input'),
                      controller: _codeCtrl,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: l10n.wsInviteCodeLabel,
                        hintText: l10n.wsInviteCodeHint,
                      ),
                      onSubmitted: (_) => _lookup(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    key: const ValueKey('preview-invite-btn'),
                    onPressed: _loadingPreview ? null : _lookup,
                    child: Text(
                      _loadingPreview ? l10n.wsLookingUp : l10n.wsLookupBtn,
                    ),
                  ),
                ],
              ),
              if (_errMsg != null) ...[
                const SizedBox(height: 10),
                Text(_errMsg!, style: TextStyle(fontSize: 12, color: c.danger)),
              ],
              if (_preview != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.brand.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _preview!.scopeName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.wsInviterLine(_preview!.inviterName),
                        style: TextStyle(fontSize: 12, color: c.inkSec),
                      ),
                      if (_preview!.shadowDisplayName != null)
                        Text(
                          l10n.wsShadowTakeover(
                            _preview!.shadowDisplayName!,
                            _preview!.shadowTaskCount,
                          ),
                          style: TextStyle(fontSize: 12, color: c.brand),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('confirm-join-invite-btn'),
          onPressed: _preview == null
              ? null
              : () => Navigator.of(context).pop(_codeCtrl.text.trim()),
          child: Text(l10n.wsConfirmJoinBtn),
        ),
      ],
    );
  }
}
