import 'package:material_ui/material_ui.dart';

import '../../core/theme/oncue_theme.dart';

/// Keep the entire setting clickable while matching the desktop switch size.
class SettingToggle extends StatelessWidget {
  const SettingToggle({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.dense,
  });
  final Widget title;
  final Widget? subtitle;
  final bool value;
  final bool? dense;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (!OnCueTextStyles.isDesktop) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: dense,
        title: title,
        subtitle: subtitle,
        value: value,
        onChanged: onChanged,
      );
    }
    return MergeSemantics(
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        enabled: onChanged != null,
        title: title,
        subtitle: subtitle,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        trailing: SizedBox(
          width: 40,
          child: FittedBox(
            child: Switch(value: value, onChanged: onChanged),
          ),
        ),
      ),
    );
  }
}
