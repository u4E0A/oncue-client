import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_x.dart';
import '../theme/oncue_theme.dart';

Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final l10n = context.l10n;
  final effectiveConfirm = confirmLabel ?? l10n.commonConfirm;
  final effectiveCancel = cancelLabel ?? l10n.commonCancel;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final c = ctx.oncueColors;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(effectiveCancel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: c.danger)
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(effectiveConfirm),
          ),
        ],
      );
    },
  );
  return ok == true;
}

Future<DateTime?> pickLocalDateTime(
  BuildContext context, {
  DateTime? initial,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final seed = (initial ?? DateTime.now().add(const Duration(hours: 2)))
      .toLocal();
  final start = firstDate ?? DateTime(2020);
  final end = lastDate ?? DateTime(2035);
  final pickedDate = await showDatePicker(
    context: context,
    initialDate: seed,
    firstDate: seed.isBefore(start) ? seed : start,
    lastDate: seed.isAfter(end) ? seed : end,
  );
  if (pickedDate == null || !context.mounted) return null;

  final pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(seed),
  );
  if (pickedTime == null) return null;

  return DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );
}

void showOnCueSnackBar(
  BuildContext context,
  String message, {
  bool clearExisting = false,
  Duration? duration,
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  if (clearExisting) messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: duration ?? const Duration(milliseconds: 4000),
    ),
  );
}
