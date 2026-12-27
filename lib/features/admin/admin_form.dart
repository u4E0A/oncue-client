import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/billing_models.dart';
import '../../core/network/admin_session.dart';
import '../../core/widgets/widgets.dart';
import '../settings/setting_toggle.dart';

class AdminField {
  const AdminField(
    this.key,
    this.label, {
    this.options,
    this.switchValue = false,
    this.secret = false,
    this.number = false,
    this.required = false,
    this.lines = 1,
    this.help,
    this.full = false,
    this.optionalNumber = false,
    this.readOnly = false,
    this.currencyDigits,
  });
  final String key, label;
  final Map<String, String>? options;
  final bool switchValue,
      secret,
      number,
      required,
      full,
      optionalNumber,
      readOnly;
  final int lines;
  final int? currencyDigits;
  final String? help;
}

/// An independent draft for each settings section. Only explicitly listed keys
/// can be submitted. Untouched password fields never replace server secrets.
class AdminForm extends StatefulWidget {
  const AdminForm({
    super.key,
    required this.title,
    required this.fields,
    required this.initial,
    required this.submit,
    this.label,
    this.note,
    this.extra,
    this.changedOnly = false,
  });
  final String title;
  final String? note, label;
  final List<AdminField> fields;
  final AdminData initial;
  final bool changedOnly;
  final void Function(AdminData) submit;
  final Widget Function(AdminData)? extra;
  @override
  State<AdminForm> createState() => _AdminFormState();
}

class _AdminFormState extends State<AdminForm> {
  final _form = GlobalKey<FormState>();
  final AdminData _edited = {};

  dynamic _value(AdminField f) => _edited.containsKey(f.key)
      ? _edited[f.key]
      : f.secret
      ? ''
      : widget.initial[f.key] ?? (f.switchValue ? false : null);

  AdminData _payload({bool changes = false}) {
    final out = <String, dynamic>{};
    for (final f in widget.fields) {
      if (changes && !_edited.containsKey(f.key)) continue;
      final v = _value(f);
      if (f.secret && (v == null || v == '')) continue;
      if (f.currencyDigits != null) {
        out[f.key] = parseBillingAmount(v?.toString() ?? '', f.currencyDigits!);
      } else if (f.number) {
        if (v == null && !f.optionalNumber) continue;
        out[f.key] = int.tryParse('$v'.trim());
      } else if (v != null) {
        out[f.key] = v is String && !f.secret && f.lines == 1 ? v.trim() : v;
      }
    }
    return out;
  }

  Widget _control(AdminField f) {
    final value = _value(f);
    final l = context.l10n;
    final key = ValueKey('admin-field-${f.key}');
    void update(dynamic v) => setState(() => _edited[f.key] = v);
    if (f.switchValue) {
      return SettingToggle(
        key: key,
        title: Text(f.label),
        value: value == true,
        onChanged: f.readOnly ? null : update,
        subtitle: f.help == null ? null : Text(f.help!),
      );
    }
    final decoration = InputDecoration(
      labelText: f.label,
      helperText: f.help,
      helperMaxLines: 4,
      errorMaxLines: 3,
      alignLabelWithHint: true,
    );
    if (f.options != null) {
      return DropdownButtonFormField<String>(
        key: key,
        decoration: decoration,
        isExpanded: true,
        initialValue: f.options!.containsKey(value) ? value as String? : null,
        items: [
          for (final opt in f.options!.entries)
            DropdownMenuItem(
              value: opt.key,
              child: Text(
                opt.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: f.readOnly ? null : update,
        validator: (v) => f.required && v == null ? l.admRequired : null,
      );
    }
    return TextFormField(
      key: key,
      enabled: !f.readOnly,
      initialValue: value?.toString() ?? '',
      decoration: decoration,
      obscureText: f.secret,
      enableSuggestions: !f.secret,
      autocorrect: false,
      minLines: f.lines,
      maxLines: f.lines == 1 ? 1 : f.lines + 6,
      keyboardType: f.currencyDigits != null
          ? const TextInputType.numberWithOptions(decimal: true)
          : f.number
          ? TextInputType.number
          : null,
      onChanged: update,
      validator: (v) {
        final raw = v?.trim() ?? '';
        if (raw.isEmpty && f.required) return l.admRequired;
        if (f.currencyDigits != null &&
            raw.isNotEmpty &&
            parseBillingAmount(raw, f.currencyDigits!) == null) {
          return l.admPriceHint;
        }
        if (f.number &&
            (!f.optionalNumber || raw.isNotEmpty) &&
            int.tryParse(raw) == null) {
          return l.admInteger;
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return OnCueSectionCard(
      title: widget.title,
      subtitle: widget.note,
      child: Form(
        key: _form,
        child: LayoutBuilder(
          builder: (_, box) {
            final half = box.maxWidth > 580
                ? (box.maxWidth - 16) / 2
                : box.maxWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final f in widget.fields)
                      SizedBox(
                        width: f.full || f.lines > 1 || f.switchValue
                            ? box.maxWidth
                            : half,
                        child: _control(f),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (widget.extra != null) widget.extra!(_payload()),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: widget.changedOnly && _edited.isEmpty
                        ? null
                        : () {
                            if (!_form.currentState!.validate()) return;
                            final data = _payload(changes: widget.changedOnly);
                            if (data.isNotEmpty) widget.submit(data);
                          },
                    child: Text(widget.label ?? l.commonSave),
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
