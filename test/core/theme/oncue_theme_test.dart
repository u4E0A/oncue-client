import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';

void main() {
  testWidgets(
    'Desktop headings stay distinct from controls and body text',
    (tester) async {
      for (final theme in [OnCueTheme.light(), OnCueTheme.dark()]) {
        final text = theme.textTheme;
        expect(text.titleLarge!.fontWeight, FontWeight.w600);
        expect(text.bodyMedium!.fontWeight, FontWeight.w400);
        expect(text.bodyMedium!.fontSize, 13);
        expect(text.bodyMedium!.fontFamilyFallback, contains('Noto Sans SC'));
        final button = theme.filledButtonTheme.style!.textStyle!.resolve({})!;
        expect(button.fontWeight, FontWeight.w500);
        expect(button.fontFamilyFallback, text.bodyMedium!.fontFamilyFallback);
        final time = OnCueTextStyles.monoNum(text.bodySmall!);
        expect(
          time.fontFamily,
          theme.platform == TargetPlatform.windows ? 'Consolas' : 'Menlo',
        );
        expect(time.fontFamilyFallback, contains('PingFang SC'));
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'Mobile keeps its native type and original weight scale even at tablet widths',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final theme = OnCueTheme.light();
      await tester.pumpWidget(
        MaterialApp(theme: theme, home: const Scaffold()),
      );
      expect(OnCueTextStyles.isDesktop, isFalse);
      expect(theme.textTheme.titleLarge!.fontWeight, FontWeight.w700);
      expect(theme.textTheme.labelLarge!.fontWeight, FontWeight.w500);
      expect(
        theme.textTheme.bodyMedium!.fontFamily,
        ThemeData().textTheme.bodyMedium!.fontFamily,
      );
      final button = theme.filledButtonTheme.style!.textStyle!.resolve({})!;
      expect(button.fontWeight, FontWeight.w600);
      expect(button.fontSize, 13);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
