import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/task_detail/task_handoff_section.dart';
import 'package:oncue_client/features/task_detail/task_schedule_section.dart';

import '../../helpers/localized_test_app.dart';

class _PreviewApi extends Fake implements OnCueApiClient {
  final previews = <int, Completer<RippleImpact>>{};
  final members = <String, Completer<RadarSnapshot>>{};

  @override
  Future<RippleImpact> ripplePreview(
    String taskId, {
    required DateTime proposedDueAt,
    int? proposedDurationMinutes,
  }) {
    final request = Completer<RippleImpact>();
    previews[proposedDurationMinutes!] = request;
    return request.future;
  }

  @override
  Future<RadarSnapshot> radar(
    String scopeId,
    String userId, {
    DateTime? from,
    int durationMinutes = 60,
  }) {
    final request = Completer<RadarSnapshot>();
    members[userId] = request;
    return request.future;
  }
}

const _task = TaskCard(
  taskId: 't1',
  scopeId: 'team',
  creatorId: 'a',
  assigneeId: 'a',
  state: TaskState.ready,
  title: '同步进度',
);

Widget _host(_PreviewApi api, Widget child) => ProviderScope(
  overrides: [apiClientProvider.overrideWithValue(api)],
  child: buildLocalizedTestApp(
    theme: OnCueTheme.light(),
    home: Scaffold(body: child),
  ),
);

void main() {
  setUpAll(ensureTestDateFormatting);

  testWidgets(
    'desktop delay keeps the existing future start time as its base',
    (tester) async {
      final due = DateTime(DateTime.now().year + 1, 1, 2, 12, 30);
      DateTime? actual;
      await tester.pumpWidget(
        _host(
          _PreviewApi(),
          TaskScheduleSection(
            task: _task.copyWith(timeMode: TimeMode.exact, dueAt: due),
            draft: null,
            isReadOnly: false,
            onChanged: (draft) => actual = draft.dueLocal,
          ),
        ),
      );
      await tester.tap(find.text('推迟 1 小时'));
      expect(actual, due.add(const Duration(hours: 1)));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('schedule preview ignores superseded drafts and late responses', (
    tester,
  ) async {
    final api = _PreviewApi();
    final due = DateTime(2026, 12, 9, 10);
    TaskScheduleDraft draft = (
      mode: TimeMode.exact,
      dueLocal: due,
      durationMinutes: 30,
      flexWindowEndLocal: null,
    );
    await tester.pumpWidget(
      _host(
        api,
        StatefulBuilder(
          builder: (context, setState) => TaskScheduleSection(
            task: _task,
            draft: draft,
            isReadOnly: false,
            onChanged: (next) => setState(() => draft = next),
          ),
        ),
      ),
    );
    Future<void> change(int minutes) async {
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .onChanged!(minutes);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
    }

    await change(60);
    await change(90);
    expect(api.previews.keys, [60, 90]);
    api.previews[90]!.complete(
      RippleImpact(
        taskId: 't1',
        proposedDueAt: due,
        proposedDurationMinutes: 90,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('余量充足，无需顺延后续任务'), findsOneWidget);
    api.previews[60]!.complete(
      RippleImpact(
        taskId: 't1',
        proposedDueAt: due,
        proposedDurationMinutes: 60,
        hasHardConflict: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('余量充足，无需顺延后续任务'), findsOneWidget);
    await tester.tap(find.text('待定'));
    await tester.pumpAndSettle();
    expect(find.text('余量充足，无需顺延后续任务'), findsNothing);
  });

  testWidgets(
    'handoff only shows the selected member and clears a removed target',
    (tester) async {
      final api = _PreviewApi();
      final members = ['a', 'b', 'c']
          .map(
            (id) => ScopeMember(scopeId: 'team', userId: id, displayName: id),
          )
          .toList();
      Widget section(List<ScopeMember> roster) =>
          _host(api, TaskHandoffSection(task: _task, scopeMembers: roster));
      await tester.pumpWidget(section(members));
      for (final id in ['b', 'c']) {
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(id).last);
        await tester.pumpAndSettle();
      }
      api.members['c']!.complete(
        const RadarSnapshot(userId: 'c', activeTaskCount: 2),
      );
      await tester.pumpAndSettle();
      api.members['b']!.complete(
        const RadarSnapshot(userId: 'b', activeTaskCount: 7),
      );
      await tester.pumpAndSettle();
      expect(find.text('当前进行中 2 项'), findsOneWidget);
      expect(find.text('当前进行中 7 项'), findsNothing);
      await tester.pumpWidget(section(members.take(2).toList()));
      await tester.pumpAndSettle();
      expect(find.text('确认转派'), findsNothing);
    },
  );
}
