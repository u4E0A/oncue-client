import 'package:material_ui/material_ui.dart';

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
    final disabled = isOffline || saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('profile-display-name-input'),
          controller: displayNameController,
          enabled: !disabled,
          maxLength: 40,
          decoration: const InputDecoration(labelText: '显示名称', counterText: ''),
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
                decoration: const InputDecoration(
                  labelText: '用户名',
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
                decoration: const InputDecoration(
                  labelText: '邮箱（可选）',
                  hintText: '留空可移除绑定',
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
            child: Text(saving ? '保存中…' : '保存个人资料'),
          ),
        ),
      ],
    );
  }
}
