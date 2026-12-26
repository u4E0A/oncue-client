import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../auth/auth_controller.dart';
import '../workspace/api_error_feedback.dart';

/// Mutations belong to the signed-in user and server that opened the section.
mixin SettingsActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool saving = false;
  Future<void> runAction(Future<void> Function(OnCueApiClient) action) async {
    if (!mounted ||
        saving ||
        ref.read(authControllerProvider).isOfflineSession) {
      return;
    }
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    setState(() => saving = true);
    try {
      await action(api);
    } on ApiProblemException catch (error) {
      if (mounted && api == ref.read(apiClientProvider)) {
        await showApiErrorOrQuotaDialog(
          context: context,
          ref: ref,
          error: error,
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> showOnce(String title, String value) async {
    if (!mounted || value.isEmpty) return;
    final l = context.l10n;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.desktopOnce),
              const SizedBox(height: 10),
              SelectableText(
                value,
                style: OnCueTextStyles.monoNum(const TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.commonClose),
          ),
        ],
      ),
    );
  }
}
