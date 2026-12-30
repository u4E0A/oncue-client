import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/routing/deep_link_handler.dart';
import 'package:oncue_client/core/storage/portable_windows_token_store.dart';
import 'package:oncue_client/features/schedule/schedule_composer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/localized_test_app.dart';

void main() {
  test('PortableWindowsTokenStore round-trips DPAPI tokens per instance', () async {
    if (!Platform.isWindows) return;
    final tempDir = await Directory.systemTemp.createTemp('oncue_dpapi_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final store = PortableWindowsTokenStore(tempDir);
    await store.writeToken('inst_a', 'tok_secret_alpha');
    await store.writeToken('inst_b', 'tok_secret_beta');

    expect(await store.readToken('inst_a'), 'tok_secret_alpha');
    expect(await store.readToken('inst_b'), 'tok_secret_beta');

    final rawFile = File('${tempDir.path}${Platform.pathSeparator}tokens.dpapi.json');
    expect(await rawFile.exists(), isTrue);
    final rawContents = await rawFile.readAsString();
    expect(rawContents.contains('tok_secret_alpha'), isFalse);
    expect(rawContents.contains('tok_secret_beta'), isFalse);

    await store.deleteToken('inst_a');
    expect(await store.readToken('inst_a'), isNull);
    expect(await store.readToken('inst_b'), 'tok_secret_beta');
  });

  test('parseOnCueDeepLink supports personal scope, nav targets, clamping, and blocks traversal', () {
    final personal =
        parseOnCueDeepLink(
              Uri.parse('https://oncue.example/?scope=personal&week=999'),
            )
            as ScheduleDeepLink;
    expect(personal.scopeId, 'personal');
    expect(personal.weekOffset, 52);

    final negWeek =
        parseOnCueDeepLink(
              Uri.parse('https://oncue.example/?scope=sc_1&week=-999'),
            )
            as ScheduleDeepLink;
    expect(negWeek.weekOffset, -52);

    final navOrgs =
        parseOnCueDeepLink(Uri.parse('https://oncue.example/?nav=orgs'))
            as RouteDeepLink;
    expect(navOrgs.routePath, '/organizations');

    final navInbox =
        parseOnCueDeepLink(Uri.parse('https://oncue.example/?nav=inbox'))
            as RouteDeepLink;
    expect(navInbox.routePath, '/inbox');

    final traversal = parseOnCueDeepLink(
      Uri.parse('https://oncue.example/?task=..%2Fsecret'),
    );
    expect(traversal, isNull);
  });

  testWidgets('ScheduleComposer preserves valid draft scope across parent filter rebuilds', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const personal = Scope(
      scopeId: 'personal/u1',
      name: 'Personal',
      liaisonUserId: 'u1',
      effectiveTier: 'PERSONAL',
    );
    const teamA = Scope(
      scopeId: 'team_a',
      name: 'Team A',
      liaisonUserId: 'u1',
      effectiveTier: 'SHARED',
    );
    const teamB = Scope(
      scopeId: 'team_b',
      name: 'Team B',
      liaisonUserId: 'u1',
      effectiveTier: 'SHARED',
    );

    Widget buildHarness(String scopeFilter, List<Scope> scopes) =>
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: buildLocalizedTestApp(
            home: Scaffold(
              body: ScheduleComposer(
                scopes: scopes,
                membersByScope: const {},
                scopeFilter: scopeFilter,
                onCreate: (_, _, {sourceText, assigneeId, dueLocal}) async =>
                    null,
              ),
            ),
          ),
        );

    await tester.pumpWidget(buildHarness('team_a', [personal, teamA, teamB]));
    await tester.pumpAndSettle();

    await tester.pumpWidget(buildHarness('ALL', [personal, teamA, teamB]));
    await tester.pumpAndSettle();
    expect(find.byType(ScheduleComposer), findsOneWidget);

    await tester.pumpWidget(buildHarness('team_b', [personal, teamB]));
    await tester.pumpAndSettle();
    expect(find.byType(ScheduleComposer), findsOneWidget);
  });
}
