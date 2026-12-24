import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';

class ProfileEditorSection extends StatelessWidget {
  const ProfileEditorSection({
    super.key,
    required this.displayNameController,
    required this.usernameController,
    required this.emailController,
    required this.isOffline,
    required this.saving,
    required this.onChanged,
    required this.onSave,
  });

  final TextEditingController displayNameController;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final bool isOffline;
  final bool saving;
  final VoidCallback onChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final disabled = isOffline || saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('profile-display-name-input'),
          controller: displayNameController,
          enabled: !disabled,
          maxLength: 40,
          decoration: InputDecoration(
            labelText: l10n.settingsProfileDisplayName,
            counterText: '',
          ),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('profile-username-input'),
                controller: usernameController,
                enabled: !disabled,
                maxLength: 32,
                decoration: InputDecoration(
                  labelText: l10n.settingsProfileUsername,
                  counterText: '',
                ),
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const ValueKey('profile-email-input'),
                controller: emailController,
                enabled: !disabled,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.settingsProfileEmailOptional,
                  hintText: l10n.settingsProfileEmailHint,
                ),
                onChanged: (_) => onChanged(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonal(
            key: const ValueKey('save-profile-btn'),
            onPressed: disabled ? null : onSave,
            child: Text(
              saving ? l10n.commonSaving : l10n.settingsProfileSaveBtn,
            ),
          ),
        ),
      ],
    );
  }
}
