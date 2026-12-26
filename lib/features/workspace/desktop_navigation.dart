import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/core_providers.dart';

enum DesktopSettingsTab {
  account,
  preferences,
  ai,
  billing,
  workspaces,
  developer,
  device,
}

final desktopSettingsTabProvider = StateProvider<DesktopSettingsTab>((ref) {
  ref.watch(apiClientProvider);
  return DesktopSettingsTab.account;
});

// A new request can target the same item again after scrolling or filtering.
final factFocusProvider = StateProvider<({String factId, Object request})?>((
  ref,
) {
  ref.watch(apiClientProvider);
  return null;
});
