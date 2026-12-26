import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/widgets/api_error_dialog.dart';
import '../billing/billing_providers.dart';

Future<void> showApiErrorOrQuotaDialog({
  required BuildContext context,
  WidgetRef? ref,
  required ApiProblemException error,
}) {
  final read =
      ref?.read ?? ProviderScope.containerOf(context, listen: false).read;
  final billingEnabled = read(isBillingEnabledProvider);
  final externalCheckoutEnabled = read(inAppExternalCheckoutEnabledProvider);
  return showApiErrorDialog(
    context: context,
    error: error,
    billingEnabled: billingEnabled,
    externalCheckoutEnabled: externalCheckoutEnabled,
    onOpenBilling: billingEnabled ? () => context.push('/billing') : null,
  );
}
